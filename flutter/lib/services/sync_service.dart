import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'database_helper.dart';
import 'database_models.dart';
import 'connectivity_service.dart';

class SyncService {
  static final SyncService instance = SyncService._init();
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ConnectivityService _connectivity = ConnectivityService.instance;

  // 💡 FOR PHYSICAL DEVICES (USB): Run 'adb reverse tcp:8000 tcp:8000' and use 'localhost'
  // 💡 FOR EMULATORS: Use '10.0.2.2'
  // 💡 FOR WIFI: Use your computer's IP (e.g., '192.168.1.5')
  static const String baseUrl = 'https://hackfusion-backend.vercel.app';

  SyncService._init() {
    _startConnectivityListener();
  }

  bool _isSyncing = false;
  StreamSubscription? _connectivitySubscription;
  bool _wasOffline = false;

  void _startConnectivityListener() {
    // Listen for connectivity changes
    _connectivitySubscription = _connectivity.connectionStatus.listen((
      isConnected,
    ) {
      if (isConnected && _wasOffline) {
        // Connection restored, trigger sync
        print('Connection restored, triggering sync...');
        syncAll();
        _wasOffline = false;
      } else if (!isConnected) {
        _wasOffline = true;
      }
    });
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }

  Future<bool> syncAll() async {
    if (_isSyncing) {
      print('Sync already in progress');
      return false;
    }

    final isConnected = await _connectivity.isConnected();
    if (!isConnected) {
      print('No internet connection');
      return false;
    }

    _isSyncing = true;
    try {
      await _syncUserInfo();

      // Sync site info if user exists
      final user = await _db.getUserInfo();
      if (user != null && user.siteId != 0) {
        await syncSiteInfo(user.siteId);
      }

      await _syncAttendanceLogs();
      print('Sync completed successfully');
      return true;
    } catch (e) {
      print('Sync failed: $e');
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncUserInfo() async {
    final userInfo = await _db.getUserInfo();
    if (userInfo == null || userInfo.isSynced) return;

    try {
      // Determine endpoint based on role
      final endpoint = userInfo.role.toLowerCase() == 'worker' ? '/workers/' : '/coordinators/';

      // Upload selfie if exists
      String? uploadedSelfieUrl;
      if (userInfo.selfieUrl.isNotEmpty &&
          File(userInfo.selfieUrl).existsSync()) {
        uploadedSelfieUrl = await _uploadSelfie(userInfo.selfieUrl);
      }

      // Prepare user data mapping to backend Schema
      final userData = {
        'name': userInfo.name,
        'phone': userInfo.phone,
        'pfp': uploadedSelfieUrl ?? userInfo.selfieUrl,
        'location': '',
        'imei': userInfo.deviceId,
        'role': userInfo.role.toLowerCase(),
        'sid': userInfo.siteId,
      };

      if (userInfo.role.toLowerCase() == 'worker') {
        userData['wage'] = userInfo.wage.toDouble();
        userData['tot_hrs'] = userInfo.totalHours.toDouble();
      } else {
        userData['salary'] = userInfo.wage.toDouble();
      }

      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _db.markUserInfoAsSynced();
        print('UserInfo synced successfully');
      } else {
        print('Failed to sync UserInfo: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error syncing UserInfo: $e');
    }
  }

  Future<void> _syncAttendanceLogs() async {
    final unsyncedLogs = await _db.getUnsyncedAttendanceLogs();

    for (final log in unsyncedLogs) {
      try {
        // Upload selfie if exists
        String? uploadedSelfieUrl;
        if (log.selfiePath.isNotEmpty && File(log.selfiePath).existsSync()) {
          uploadedSelfieUrl = await _uploadSelfie(log.selfiePath);
        }

        // Prepare attendance data
        final attendanceData = {
          'check_in_time': log.checkInTime,
          'check_out_time': log.checkOutTime,
          'date': log.date,
          'location': log.location,
          'url': uploadedSelfieUrl ?? '',
          'wid': log.wid,
          'imei': log.imei,
          'flag': log.flag,
          'fraud_score': log.fraudScore,
        };

        final response = await http.post(
          Uri.parse('$baseUrl/attendance/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(attendanceData),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          await _db.markAttendanceAsSynced(log.localId!);
          print('Attendance log ${log.localId} synced successfully');
        } else {
          print('Failed to sync attendance log: ${response.statusCode} - ${response.body}');
        }
      } catch (e) {
        print('Error syncing attendance log ${log.localId}: $e');
      }
    }
  }

  Future<String?> _uploadSelfie(String localPath) async {
    try {
      final file = File(localPath);
      if (!file.existsSync()) return null;

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload'),
      );

      request.files.add(await http.MultipartFile.fromPath('file', localPath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['url'] as String?;
      } else {
        print('Failed to upload selfie: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error uploading selfie: $e');
      return null;
    }
  }

  // Fetch worker list for supervisors
  Future<void> syncWorkerList(int siteId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/workers/site/$siteId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> workers = jsonDecode(response.body);

        // Clear existing worker list
        final existingWorkers = await _db.getAllWorkers();
        for (final worker in existingWorkers) {
          await _db.deleteWorkerList(worker.localId!);
        }

        // Insert new worker list
        for (final workerData in workers) {
          final worker = WorkerList(
            workerId: workerData['wid'],
            workerName: workerData['name'],
            workerWage: (workerData['wage'] as num).toInt(),
            workerHours: (workerData['tot_hrs'] as num).toInt(),
            workerLastsync: DateTime.now().toIso8601String(),
            isSynced: true,
          );
          await _db.createWorkerList(worker);
        }
        print('Worker list synced successfully');
      }
    } catch (e) {
      print('Error syncing worker list: $e');
    }
  }

  // Fetch attendance history for supervisors
  Future<void> syncAttendanceHistory(int workerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/attendance/worker/$workerId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> attendances = jsonDecode(response.body);

        for (final attendanceData in attendances) {
          final history = AttendanceHistory(
            workerId: attendanceData['wid'],
            workerName: '', // Will need to fetch from worker list
            inTime: attendanceData['check_in_time'],
            outTime: attendanceData['check_out_time'],
            flag: attendanceData['flag'] == true ? 'Verified' : 'Flagged',
            isSynced: true,
          );
          await _db.createAttendanceHistory(history);
        }
        print('Attendance history synced successfully');
      }
    } catch (e) {
      print('Error syncing attendance history: $e');
    }
  }

  // Fetch site info
  Future<void> syncSiteInfo(int siteId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/sites/$siteId'));

      if (response.statusCode == 200) {
        final siteData = jsonDecode(response.body);
        final siteInfo = SiteInfo(
          siteId: siteData['sid'] ?? siteId,
          siteName: siteData['sname'] ?? 'Unknown Site',
          latitude: (siteData['latitude'] as num).toDouble(),
          longitude: (siteData['longitude'] as num).toDouble(),
          radius: (siteData['radius'] as num).toDouble(),
        );

        await _db.createSiteInfo(siteInfo);
        print('Site info synced successfully');
      } else {
        print('Failed to sync site info: ${response.statusCode}');
      }
    } catch (e) {
      print('Error syncing site info: $e');
    }
  }
}
