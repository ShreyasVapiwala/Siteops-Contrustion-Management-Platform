import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:http/http.dart' as http;

class MaterialUsagePage extends StatefulWidget {
  const MaterialUsagePage({super.key});

  @override
  State<MaterialUsagePage> createState() => _MaterialUsagePageState();
}

class _MaterialUsagePageState extends State<MaterialUsagePage> {
  static const String _baseUrl = 'http://192.168.29.253:8000';
  static const List<String> _candidateLabels = [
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
  ];

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _materialController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _taskController = TextEditingController();

  File? _imageFile;
  Size? _imageSize;
  final ImagePicker _picker = ImagePicker();
  bool _isSubmitting = false;
  bool _isDetecting = false;
  List<_Detection> _detections = [];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 50,
      );
      if (photo != null) {
        final file = File(photo.path);
        setState(() {
          _imageFile = file;
          _detections = [];
        });
        await _loadImageSize(file);
        await _detectMaterials();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error selecting photo: $e")));
    }
  }

  void _showImageSourcePicker() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please capture a photo of the material/usage"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Get Current Location
      Position position = await _determinePosition();

      // 2. Get Timestamp
      String timestamp = DateTime.now().toIso8601String();
      String formattedTime = DateFormat(
        'yyyy-MM-dd HH:mm:ss',
      ).format(DateTime.now());

      // 3. Prepare Data for Local Storage / Sync
      // Note: This data would be saved to SQLite/Local Storage here.
      // For now, we are simulating the structure.
      final Map<String, dynamic> materialData = {
        'material': _materialController.text,
        'quantity': int.tryParse(_quantityController.text) ?? 0,
        'task': _taskController.text,
        'photoPath': _imageFile!.path,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': timestamp,
        'synced': false,
      };

      print("Saving Material Data: $materialData");

      // Validate mock save
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Material usage logged at $formattedTime!"),
            backgroundColor: Colors.green,
          ),
        );
        _resetForm();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _loadImageSize(File file) async {
    final completer = Completer<Size?>();
    final stream = Image.file(file).image.resolve(const ImageConfiguration());

    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        completer.complete(
          Size(info.image.width.toDouble(), info.image.height.toDouble()),
        );
        stream.removeListener(listener);
      },
      onError: (_, __) {
        completer.complete(null);
        stream.removeListener(listener);
      },
    );

    stream.addListener(listener);
    final size = await completer.future;
    if (!mounted) return;
    setState(() {
      _imageSize = size;
    });
  }

  Future<void> _detectMaterials() async {
    if (_imageFile == null) return;

    setState(() {
      _isDetecting = true;
    });

    try {
      final uri = Uri.parse('$_baseUrl/vision/materials/detect').replace(
        queryParameters: {'candidate_labels': _candidateLabels.join(',')},
      );
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath('file', _imageFile!.path),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        throw Exception(
          'Detection failed: ${response.statusCode} ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final detections = (data['detections'] as List<dynamic>? ?? [])
          .map((item) => _Detection.fromJson(item as Map<String, dynamic>))
          .toList();

      if (mounted) {
        setState(() {
          _detections = detections;
        });

        if (detections.isNotEmpty) {
          _materialController.text = detections.first.label;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No materials detected in the photo.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Detection error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDetecting = false;
        });
      }
    }
  }

  void _resetForm() {
    _materialController.clear();
    _quantityController.clear();
    _taskController.clear();
    setState(() {
      _imageFile = null;
      _imageSize = null;
      _detections = [];
    });
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled. Please enable GPS.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium, // Speed vs Battery balance
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Material Tracking",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24, // Increased font size as requested
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF335CC1),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              height: 120, // Increased height slightly
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF335CC1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.handyman_rounded,
                    color: Colors.white70,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Log material distribution for your site",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 4,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.edit_note,
                              color: Color(0xFF335CC1),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "Usage Details",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF335CC1),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 30, thickness: 1),

                        _buildTextField(
                          "Material Type",
                          _materialController,
                          Icons.category,
                        ),
                        _buildTextField(
                          "Quantity (Units)",
                          _quantityController,
                          Icons.inventory_2,
                          isNumber: true,
                        ),
                        _buildTextField(
                          "Current Task",
                          _taskController,
                          Icons.task_alt,
                        ),

                        // Photo Input Section
                        const SizedBox(height: 10),
                        const Text(
                          "Evidence Photo",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _showImageSourcePicker,
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            height: 180,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: _imageFile == null
                                    ? Colors.grey.shade300
                                    : const Color(0xFF335CC1),
                                width: 2,
                                style: _imageFile == null
                                    ? BorderStyle.solid
                                    : BorderStyle.solid,
                              ),
                            ),
                            child: _imageFile == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_a_photo_rounded,
                                        size: 50,
                                        color: const Color(
                                          0xFF335CC1,
                                        ).withOpacity(0.5),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Tap to take a photo",
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        return Stack(
                                          children: [
                                            Positioned.fill(
                                              child: Image.file(
                                                _imageFile!,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                            Positioned.fill(
                                              child: CustomPaint(
                                                painter: _DetectionPainter(
                                                  detections: _detections,
                                                  imageSize: _imageSize,
                                                  textDirection:
                                                      Directionality.of(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 10,
                                              top: 10,
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.edit,
                                                  size: 20,
                                                  color: Color(0xFF335CC1),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 12),
                        if (_imageFile != null)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isDetecting
                                      ? null
                                      : _detectMaterials,
                                  icon: _isDetecting
                                      ? const SizedBox(
                                          height: 16,
                                          width: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.auto_awesome),
                                  label: Text(
                                    _isDetecting
                                        ? "Detecting..."
                                        : "Detect Materials",
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (_detections.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _detections
                                  .map(
                                    (detection) => Chip(
                                      label: Text(
                                        "${detection.label} ${(detection.confidence * 100).toStringAsFixed(1)}%",
                                      ),
                                      backgroundColor: const Color(0xFFEAF0FF),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF335CC1),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 4,
                              shadowColor: const Color(
                                0xFF335CC1,
                              ).withOpacity(0.4),
                            ),
                            onPressed: _isSubmitting ? null : _submitMaterial,
                            child: _isSubmitting
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    "SUBMIT RECORD",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: (v) => v!.isEmpty ? "This field is required" : null,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF335CC1), size: 22),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF335CC1), width: 2),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          floatingLabelStyle: const TextStyle(
            color: Color(0xFF335CC1),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _Detection {
  final Rect box;
  final String label;
  final double confidence;

  _Detection({
    required this.box,
    required this.label,
    required this.confidence,
  });

  factory _Detection.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawBox = json['box'] as List<dynamic>;
    final clipLabel = json['clip_label'] as String?;
    final clipConfidence = json['clip_confidence'] as num?;
    final yoloLabel = json['yolo_label'] as String?;
    final yoloConfidence = json['yolo_confidence'] as num?;

    return _Detection(
      box: Rect.fromLTRB(
        (rawBox[0] as num).toDouble(),
        (rawBox[1] as num).toDouble(),
        (rawBox[2] as num).toDouble(),
        (rawBox[3] as num).toDouble(),
      ),
      label: clipLabel ?? (yoloLabel ?? 'unknown'),
      confidence: (clipConfidence ?? yoloConfidence ?? 0).toDouble(),
    );
  }
}

class _DetectionPainter extends CustomPainter {
  final List<_Detection> detections;
  final Size? imageSize;
  final ui.TextDirection textDirection;

  _DetectionPainter({
    required this.detections,
    required this.imageSize,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize == null || detections.isEmpty) return;

    final scale = min(
      size.width / imageSize!.width,
      size.height / imageSize!.height,
    );
    final dx = (size.width - imageSize!.width * scale) / 2;
    final dy = (size.height - imageSize!.height * scale) / 2;

    final boxPaint = Paint()
      ..color = const Color(0xFF335CC1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final detection in detections) {
      final rect = Rect.fromLTRB(
        dx + detection.box.left * scale,
        dy + detection.box.top * scale,
        dx + detection.box.right * scale,
        dy + detection.box.bottom * scale,
      );

      canvas.drawRect(rect, boxPaint);

      final label =
          '${detection.label} ${(detection.confidence * 100).toStringAsFixed(0)}%';
      final textSpan = TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: textDirection,
      )..layout();

      final textRect = Rect.fromLTWH(
        rect.left,
        max(0, rect.top - textPainter.height - 4),
        textPainter.width + 8,
        textPainter.height + 4,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(textRect, const Radius.circular(4)),
        Paint()..color = const Color(0xFF335CC1),
      );
      textPainter.paint(canvas, Offset(textRect.left + 4, textRect.top + 2));
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionPainter oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.textDirection != textDirection;
  }
}
