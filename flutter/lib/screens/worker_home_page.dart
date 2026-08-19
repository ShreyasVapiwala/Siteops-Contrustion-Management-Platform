import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hack_fusion/services/database_service.dart';
import 'package:hack_fusion/services/database_models.dart';
import 'package:hack_fusion/services/sync_service.dart';
import 'package:hack_fusion/utils/geofence_utils.dart';
import 'package:hack_fusion/services/face_recognition_service.dart';

class WorkerHomePage extends StatefulWidget {
  const WorkerHomePage({super.key});

  @override
  State<WorkerHomePage> createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends State<WorkerHomePage> {
  bool isCheckedIn = false;
  UserInfo? currentUser;
  bool isLoading = false;

  // To track the current attendance session
  AttendanceLog? currentAttendance;

  double? _faceMatchPercentage;
  bool? _isFaceVerified;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkCurrentStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh status when page becomes visible again
    _checkCurrentStatus();
  }

  Future<void> _loadUserData() async {
    final user = await DatabaseService.instance.getCurrentUser();
    if (mounted) {
      setState(() {
        currentUser = user;
      });
    }
  }

  Future<void> _checkCurrentStatus() async {
    // Check if user is already checked in today by querying AttendanceLog
    // Look for today's attendance with empty checkOutTime
    final logs = await DatabaseService.instance.getAttendanceHistory();

    if (logs.isNotEmpty) {
      // Get today's date
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // Find today's log with no checkout time
      for (final log in logs) {
        if (log.date == today && log.checkOutTime.isEmpty) {
          setState(() {
            isCheckedIn = true;
            currentAttendance = log;
          });
          break;
        }
      }
    }
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location services are disabled.')),
      );
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are denied')),
        );
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permissions are permanently denied.'),
        ),
      );
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> _handleCheckIn() async {
    setState(() => isLoading = true);

    try {
      // 1. Capture Selfie
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
        preferredCameraDevice: CameraDevice.front,
      );

      if (image == null) {
        setState(() => isLoading = false);
        return;
      }

      // 2. Get Location
      final position = await _getCurrentLocation();
      if (position == null) {
        setState(() => isLoading = false);
        return;
      }

      final locationStr = "${position.latitude},${position.longitude}";

      // 3. Geofencing Check
      if (currentUser != null && currentUser!.siteId != 0) {
        final siteInfo = await DatabaseService.instance.getSiteInfo(
          currentUser!.siteId,
        );
        if (siteInfo != null) {
          final isWithin = GeofenceUtils.isWithinGeofence(
            position.latitude,
            position.longitude,
            siteInfo.latitude,
            siteInfo.longitude,
            siteInfo.radius,
          );

          if (!isWithin) {
            setState(() => isLoading = false);
            final distance = GeofenceUtils.calculateDistance(
              position.latitude,
              position.longitude,
              siteInfo.latitude,
              siteInfo.longitude,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "ACCESS DENIED: You are outside the designated site area.\n"
                  "Distance to site: ${distance.toStringAsFixed(0)}m (Radius: ${siteInfo.radius}m)",
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
            return; // ⛔ HARD STOP
          }
        }
      }

      // 4. Save Selfie Locally
      final selfiePath =
          await DatabaseService.instance.saveSelfieToLocal(image.path);

      // 5. Face Recognition Check
      String flag = "";
      double? matchScore;
      if (currentUser != null && currentUser!.faceEmbeddings.isNotEmpty) {
        final checkInEmbedding =
            await FaceRecognitionService.instance.getEmbedding(image.path);
        if (checkInEmbedding != null) {
          final savedEmbeddings = (jsonDecode(currentUser!.faceEmbeddings)
                  as List)
              .map((e) => (e as List).map((i) => (i as num).toDouble()).toList())
              .toList();

          double maxSimilarity = 0.0;
          for (var saved in savedEmbeddings) {
            final sim = FaceRecognitionService.instance.compare(
              checkInEmbedding,
              saved,
            );
            if (sim > maxSimilarity) maxSimilarity = sim;
          }

          matchScore = maxSimilarity;

          if (maxSimilarity < 0.50) {
            // ⛔ HARD STOP: Less than 50% match
            setState(() => isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    "ACCESS DENIED: Face identity could not be verified (<50%)."),
                backgroundColor: Colors.red,
              ),
            );
            return;
          } else if (maxSimilarity < 0.75) {
            // ⚠️ FLAG: Between 50% and 75%
            flag =
                "Identity Suspicious (${(maxSimilarity * 100).toStringAsFixed(0)}%)";
          }
        } else {
          // ⛔ HARD STOP: No face detected
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("ACCESS DENIED: No face detected in photo."),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      // 6. Create Attendance Record
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final timeStr = DateFormat('HH:mm:ss').format(now);

      final newLog = await DatabaseService.instance.createAttendance(
        checkInTime: timeStr,
        checkOutTime: "", // Empty means currently checked in
        date: dateStr,
        location: locationStr,
        selfiePath: selfiePath,
        imei: currentUser?.deviceId ?? "unknown",
        wid: currentUser?.localId, // Using localId as reference
        flag: flag,
      );

      // 7. Trigger Sync
      SyncService.instance.syncAll();

      if (mounted) {
        setState(() {
          isCheckedIn = true;
          currentAttendance = newLog;
          _faceMatchPercentage = matchScore;
          _isFaceVerified = flag.isEmpty;
        });
        if (flag.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Checked In with Warning: $flag"),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Checked In Successfully!")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleCheckOut() async {
    if (currentAttendance == null) return;

    setState(() => isLoading = true);

    try {
      // 1. Get Location (Optional for checkout, but good for verification)
      final position = await _getCurrentLocation();
      final locationStr = position != null
          ? "${position.latitude},${position.longitude}"
          : currentAttendance!.location;

      // 2. Update Attendance Record
      final now = DateTime.now();
      final timeStr = DateFormat('HH:mm:ss').format(now);

      final updatedLog = currentAttendance!.copyWith(
        checkOutTime: timeStr,
        location:
            locationStr, // Update location if needed or keep check-in location
        isSynced: false, // Mark as unsynced so it uploads
      );

      await DatabaseService.instance.updateAttendance(updatedLog);

      // 3. Trigger Sync
      SyncService.instance.syncAll();

      if (mounted) {
        setState(() {
          isCheckedIn = false;
          currentAttendance = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Checked Out Successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        title: const Text(
          "Worker Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF335CC1),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔹 TIPS SECTION
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF335CC1).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF335CC1).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: Color(0xFF335CC1),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Tip",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF335CC1),
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isCheckedIn
                                      ? "Don't forget to check out at the end of your shift!"
                                      : "Make sure you're within the site area before checking in.",
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const SizedBox(height: 20),
                    
                    /// 🔹 FACE SCAN RESULT (NEW)
                    if (isCheckedIn && _faceMatchPercentage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: (_isFaceVerified ?? true) 
                              ? Colors.green.withOpacity(0.1) 
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (_isFaceVerified ?? true) 
                                ? Colors.green.withOpacity(0.3) 
                                : Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              (_isFaceVerified ?? true) 
                                  ? Icons.verified_user 
                                  : Icons.report_problem,
                              color: (_isFaceVerified ?? true) ? Colors.green : Colors.red,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (_isFaceVerified ?? true) 
                                        ? "Face Verified" 
                                        : "Identity Flagged",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: (_isFaceVerified ?? true) ? Colors.green : Colors.red,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Match Confidence: ${(_faceMatchPercentage! * 100).toStringAsFixed(1)}%",
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    /// 🔹 TOP SECTION
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "👤 ${currentUser?.name ?? 'Worker'}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 10,
                                color: isCheckedIn ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isCheckedIn ? "Checked In" : "Checked Out",
                                style: TextStyle(
                                  color: isCheckedIn
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "📍 Site ID: ${currentUser?.siteId ?? 'N/A'}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 🔹 MAIN ACTION BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCheckedIn
                              ? Colors.red
                              : const Color(0xFF335CC1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isCheckedIn
                            ? _handleCheckOut
                            : _handleCheckIn,
                        child: Text(
                          isCheckedIn ? "CHECK OUT" : "CHECK IN",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// 🔹 INFO CARDS
                    Row(
                      children: [
                        Expanded(
                          child: _infoCard(
                            icon: Icons.access_time,
                            title: "Total Hours",
                            value: "${currentUser?.totalHours ?? 0} hrs",
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _infoCard(
                            icon: Icons.currency_rupee,
                            title: "Total Wages",
                            value:
                                "₹${((currentUser?.wage ?? 0) * (currentUser?.totalHours ?? 0))}",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    /// 🔹 TODAY'S STATUS
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Today's Status",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _statusRow(
                            Icons.login,
                            "Check-in Time",
                            isCheckedIn && currentAttendance != null
                                ? currentAttendance!.checkInTime
                                : "Not checked in",
                            isCheckedIn ? Colors.green : Colors.grey,
                          ),
                          const Divider(height: 20),
                          _statusRow(
                            Icons.logout,
                            "Check-out Time",
                            isCheckedIn ? "In progress..." : "Not checked out",
                            Colors.grey,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// 🔹 QUICK STATS
                    const Text(
                      "Quick Stats",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _statCard(
                      Icons.star,
                      "Trust Score",
                      "${currentUser?.trustScore ?? 100}",
                      Colors.amber,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// 🔹 INFO CARD WIDGET
  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF335CC1)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// 🔹 STATUS ROW WIDGET
  Widget _statusRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 🔹 STAT CARD WIDGET
  Widget _statCard(IconData icon, String title, String value, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
