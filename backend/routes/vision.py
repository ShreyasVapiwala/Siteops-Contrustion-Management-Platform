import os
from typing import List, Optional

from fastapi import APIRouter, File, HTTPException, UploadFile

router = APIRouter()

DEFAULT_LABELS = [
    "cement",
    "sand",
    "gravel",
    "steel",
    "bricks",
    "wood",
    "tiles",
    "paint",
    "pipes",
    "wire",
    "glass",
    "stone",
    "soil",
    "water tank",
    "concrete",
    "lime",
    "plaster",
    "bitumen",
    "rebar",
    "plywood",
    "insulation",
    "cable",
    "scaffolding",
]


class VisionModels:
    def __init__(self) -> None:
        self._yolo = None
        self._clip = None
        self._clip_preprocess = None
        self._clip_tokenizer = None

    def load_yolo(self):
        if self._yolo is not None:
            return self._yolo

        try:
            from ultralytics import YOLO
        except Exception as exc:  # pragma: no cover - runtime dependency
            raise HTTPException(500, f"YOLOv8 not available: {exc}")

        model_path = os.getenv("YOLOV8_MODEL", "yolov8n.pt")
        self._yolo = YOLO(model_path)
        return self._yolo

    def load_clip(self):
        if self._clip is not None:
            return self._clip, self._clip_preprocess, self._clip_tokenizer

        try:
            import open_clip
        except Exception as exc:  # pragma: no cover - runtime dependency
            raise HTTPException(500, f"CLIP not available: {exc}")

        model_name = os.getenv("CLIP_MODEL", "ViT-B-32")
        pretrained = os.getenv("CLIP_PRETRAINED", "openai")
        self._clip, _, self._clip_preprocess = open_clip.create_model_and_transforms(
            model_name, pretrained=pretrained
        )
        self._clip_tokenizer = open_clip.get_tokenizer(model_name)
        self._clip.eval()
        return self._clip, self._clip_preprocess, self._clip_tokenizer


models = VisionModels()


def _apply_clahe(image_bgr):
    import cv2

    lab = cv2.cvtColor(image_bgr, cv2.COLOR_BGR2LAB)
    l_chan, a_chan, b_chan = cv2.split(lab)
    clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8))
    l_chan = clahe.apply(l_chan)
    merged = cv2.merge((l_chan, a_chan, b_chan))
    return cv2.cvtColor(merged, cv2.COLOR_LAB2BGR)


def _decode_image(file_bytes: bytes):
    import cv2
    import numpy as np

    np_data = np.frombuffer(file_bytes, dtype=np.uint8)
    image = cv2.imdecode(np_data, cv2.IMREAD_COLOR)
    if image is None:
        raise HTTPException(400, "Invalid image file")
    return image


def _clip_classify(crops_bgr, base_labels: List[str]):
    import torch
    import numpy as np

    clip_model, preprocess, tokenizer = models.load_clip()

    # 1. Add "Negative" labels to capture background noise and avoid false positives
    negative_labels = ["ground", "pavement", "human hand", "floor", "wall", "background", "sky"]
    all_labels = base_labels + negative_labels
    
    # 2. Use Prompting for better CLIP performance
    # Research shows "a photo of [label]" or "a pile of [label]" works better
    prompts = [f"a photo of {label}" for label in all_labels]
    
    text_tokens = tokenizer(prompts)
    with torch.no_grad():
        text_features = clip_model.encode_text(text_tokens)
        text_features = text_features / text_features.norm(dim=-1, keepdim=True)

    results = []
    for crop_bgr in crops_bgr:
        # Convert BGR -> RGB -> PIL for CLIP preprocessing
        from PIL import Image
        import cv2

        crop_rgb = cv2.cvtColor(crop_bgr, cv2.COLOR_BGR2RGB)
        pil_image = Image.fromarray(crop_rgb)
        image_input = preprocess(pil_image).unsqueeze(0)

        with torch.no_grad():
            image_features = clip_model.encode_image(image_input)
            image_features = image_features / image_features.norm(dim=-1, keepdim=True)
            similarity = (100.0 * image_features @ text_features.T).softmax(dim=-1)

        conf, idx = similarity[0].max(dim=0)
        label = all_labels[int(idx)]
        
        # 3. If the top label is a negative/background label, return it with low confidence
        # or mark it as 'unknown' to avoid misclassifying background as material.
        if label in negative_labels:
            results.append(("background", 0.05))
        else:
            results.append((label, float(conf)))

    return results


@router.post("/materials/detect")
async def detect_materials(
    file: UploadFile = File(...),
    candidate_labels: Optional[str] = None,
):
    try:
        file_bytes = await file.read()
    except Exception as exc:
        raise HTTPException(400, f"Unable to read file: {exc}")

    image_bgr = _decode_image(file_bytes)
    image_bgr = _apply_clahe(image_bgr)

    yolo = models.load_yolo()
    result = yolo(image_bgr, verbose=False)[0]

    boxes = []
    crops = []
    height, width = image_bgr.shape[:2]
    for box in result.boxes:
        xyxy = box.xyxy[0].tolist()
        conf = float(box.conf[0])
        cls_idx = int(box.cls[0])
        label = result.names.get(cls_idx, "unknown")

        x1, y1, x2, y2 = [int(v) for v in xyxy]
        x1 = max(0, min(x1, width - 1))
        y1 = max(0, min(y1, height - 1))
        x2 = max(0, min(x2, width - 1))
        y2 = max(0, min(y2, height - 1))
        if x2 <= x1 or y2 <= y1:
            continue

        crop = image_bgr[y1:y2, x1:x2]
        if crop.size == 0:
            continue

        boxes.append(
            {
                "box": [x1, y1, x2, y2],
                "yolo_label": label,
                "yolo_confidence": conf,
            }
        )
        crops.append(crop)

    labels = [label.strip() for label in (candidate_labels or "").split(",") if label.strip()]
    if not labels:
        labels = DEFAULT_LABELS

    # If YOLO failed to find any objects, or even if it did, 
    # construction materials like sand/gravel might not be detected as "objects".
    # We add the whole image and a 2x2 grid as "candidate boxes" to be checked by CLIP.
    
    additional_boxes = []
    # 1. Whole image
    additional_boxes.append([0, 0, width, height])
    
    # 2. 2x2 Grid for better local detection
    mid_x, mid_y = width // 2, height // 2
    additional_boxes.append([0, 0, mid_x, mid_y])
    additional_boxes.append([mid_x, 0, width, mid_y])
    additional_boxes.append([0, mid_y, mid_x, height])
    additional_boxes.append([mid_x, mid_y, width, height])

    for box_coords in additional_boxes:
        x1, y1, x2, y2 = box_coords
        crop = image_bgr[y1:y2, x1:x2]
        if crop.size > 0:
            boxes.append({
                "box": [x1, y1, x2, y2],
                "yolo_label": "candidate",
                "yolo_confidence": 0.5,
            })
            crops.append(crop)

    clip_results = None
    if crops:
        try:
            clip_results = _clip_classify(crops, labels)
        except Exception as exc:
            print(f"CLIP error: {exc}")
            clip_results = None

    detections = []
    for idx, box in enumerate(boxes):
        clip_label = None
        clip_confidence = None
        if clip_results is not None and idx < len(clip_results):
            clip_label, clip_confidence = clip_results[idx]

        # Only include if CLIP is reasonably confident or it's a YOLO detection
        if (clip_confidence and clip_confidence > 0.2) or box["yolo_label"] != "candidate":
            detections.append(
                {
                    "box": box["box"],
                    "yolo_label": box["yolo_label"],
                    "yolo_confidence": box["yolo_confidence"],
                    "clip_label": clip_label,
                    "clip_confidence": clip_confidence,
                }
            )

    # Sort by confidence and remove redundant overlapping detections if necessary
    # For now, just return them. The UI will pick the first one.
    detections.sort(key=lambda x: (x["clip_confidence"] or 0), reverse=True)

    return {"count": len(detections), "detections": detections}
