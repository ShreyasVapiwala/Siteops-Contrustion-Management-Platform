import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class FaceRecognitionService {
  static final FaceRecognitionService instance = FaceRecognitionService._init();
  FaceRecognitionService._init();

  Interpreter? _interpreter;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableLandmarks: true,
    ),
  );

  bool _isInit = false;

  Future<void> initialize() async {
    if (_isInit) return;
    try {
      _interpreter = await Interpreter.fromAsset('lib/assets/mobilefacenet.tflite');
      _isInit = true;
      print('Face Recognition Model loaded successfully');
    } catch (e) {
      print('Error loading face recognition model: $e');
    }
  }

  Future<List<double>?> getEmbedding(String imagePath) async {
    await initialize();
    if (_interpreter == null) return null;

    final inputImage = InputImage.fromFilePath(imagePath);
    final faces = await _faceDetector.processImage(inputImage);

    if (faces.isEmpty) return null;

    // Use the first detected face
    final face = faces.first;
    final faceRect = face.boundingBox;

    // Load and crop the image
    final bytes = await File(imagePath).readAsBytes();
    img.Image? originalImage = img.decodeImage(bytes);
    if (originalImage == null) return null;

    // Crop the face from the image
    img.Image faceImage = img.copyCrop(
      originalImage,
      x: faceRect.left.toInt(),
      y: faceRect.top.toInt(),
      width: faceRect.width.toInt(),
      height: faceRect.height.toInt(),
    );

    // Resize to FaceNet input size (usually 112x112 for MobileFaceNet)
    img.Image resizedImage = img.copyResize(faceImage, width: 112, height: 112);

    // Convert to Float32 list and normalize
    var input = _imageToByteListFloat32(resizedImage, 112);
    var output = List.filled(1 * 192, 0.0).reshape([1, 192]);

    _interpreter!.run(input.reshape([1, 112, 112, 3]), output);

    // Return the embedding (first row)
    return List<double>.from(output[0]);
  }

  Float32List _imageToByteListFloat32(img.Image image, int size) {
    var convertedBytes = Float32List(1 * size * size * 3);
    var buffer = Float32List.view(convertedBytes.buffer);
    int pixelIndex = 0;
    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        var pixel = image.getPixel(j, i);
        buffer[pixelIndex++] = (pixel.r - 127.5) / 128.0;
        buffer[pixelIndex++] = (pixel.g - 127.5) / 128.0;
        buffer[pixelIndex++] = (pixel.b - 127.5) / 128.0;
      }
    }
    return convertedBytes.buffer.asFloat32List();
  }

  double compare(List<double> emb1, List<double> emb2) {
    // Cosine similarity
    double dotProduct = 0.0;
    double norm1 = 0.0;
    double norm2 = 0.0;
    for (int i = 0; i < emb1.length; i++) {
      dotProduct += emb1[i] * emb2[i];
      norm1 += emb1[i] * emb1[i];
      norm2 += emb2[i] * emb2[i];
    }
    return dotProduct / (sqrt(norm1) * sqrt(norm2));
  }

  Future<void> dispose() async {
    _interpreter?.close();
    _faceDetector.close();
  }
}
