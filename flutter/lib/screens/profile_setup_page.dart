import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;

import 'package:hack_fusion/screens/worker_home_screen.dart';
import 'package:hack_fusion/screens/supervisor_home_screen.dart';
import 'package:hack_fusion/services/database_service.dart';
import 'package:hack_fusion/services/database_models.dart';
import 'package:hack_fusion/services/sync_service.dart';
import 'package:hack_fusion/services/face_recognition_service.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String selectedRole = "Worker";
  String deviceId = "";
  bool isLoading = false;

  final ImagePicker _picker = ImagePicker();

  /// TEMP LOCAL STORAGE ONLY
  final Map<String, File?> selfies = {
    "front": null,
    "left": null,
    "right": null,
    "up": null,
    "nospecs": null,
  };

  @override
  void initState() {
    super.initState();
    _fetchDeviceId();
  }

  // 🔹 Fetch Device ID
  Future<void> _fetchDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    setState(() {
      deviceId = androidInfo.id;
    });
  }

  // 🔹 Pick & store selfie LOCALLY (TEMP)
  Future<void> _pickSelfie(String key) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image == null) return;

    final tempDir = await getTemporaryDirectory();
    final savedImage = await File(image.path).copy(
      '${tempDir.path}/${key}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    setState(() {
      selfies[key] = savedImage;
    });
  }

  // 🔥 SUBMIT PROFILE (LOCAL SQLITE + SYNC)
  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (selfies.values.any((img) => img == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please capture all selfies")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => isLoading = false);
        return;
      }

      // 🔹 Extract Embeddings for all selfies
      List<List<double>> faceEmbeddings = [];
      for (var entry in selfies.entries) {
        final emb = await FaceRecognitionService.instance.getEmbedding(
          entry.value!.path,
        );
        if (emb != null) {
          faceEmbeddings.add(emb);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Could not detect face in ${entry.key} photo")),
          );
          setState(() => isLoading = false);
          return;
        }
      }

      // 🔹 Save selfies locally
      String? frontSelfiePath;
      if (selfies['front'] != null) {
        frontSelfiePath = await DatabaseService.instance
            .saveSelfieToLocal(selfies['front']!.path);
      }

      // 🔹 Create UserInfo object
      final userInfo = UserInfo(
        name: nameController.text.trim(),
        deviceId: deviceId,
        phone: phoneController.text.trim(),
        selfieUrl: frontSelfiePath ?? '',
        role: selectedRole.toLowerCase(),
        wage: 0, // Default
        trustScore: 100, // Default
        totalHours: 0,
        siteId: 0, // Default
        isSynced: false,
        faceEmbeddings: jsonEncode(faceEmbeddings),
      );

      // 🔹 Save to SQLite
      await DatabaseService.instance.saveUser(userInfo);

      // 🔹 Mark setup done
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("profile_completed", true);

      // 🔹 Trigger Sync
      SyncService.instance.syncAll();

      // 🔹 Role-based navigation
      if (!mounted) return;

      if (selectedRole == "Worker") {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WorkerHomeScreen()),
          (route) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SupervisorHomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Complete Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF335CC1),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Full Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(10),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(labelText: "Phone Number"),
                validator: (v) => v!.length < 10 ? "Invalid phone number" : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField(
                value: selectedRole,
                items: const [
                  DropdownMenuItem(value: "Worker", child: Text("Worker")),
                  DropdownMenuItem(
                    value: "Supervisor",
                    child: Text("Supervisor"),
                  ),
                ],
                onChanged: (v) => setState(() => selectedRole = v!),
                decoration: const InputDecoration(labelText: "Role"),
              ),
              const SizedBox(height: 10),

              Text(
                "Device ID: $deviceId",
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 20),
              const Text("Capture Selfies"),

              const SizedBox(height: 10),

              Wrap(
                spacing: 12,
                children: selfies.keys.map((key) {
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () => _pickSelfie(key),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundImage: selfies[key] != null
                              ? FileImage(selfies[key]!)
                              : null,
                          child: selfies[key] == null
                              ? const Icon(Icons.camera_alt)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        key.toUpperCase(),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitProfile,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SUBMIT"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
