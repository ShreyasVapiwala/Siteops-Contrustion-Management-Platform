import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'database_helper.dart';
import 'database_models.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  final DatabaseHelper _db = DatabaseHelper.instance;

  DatabaseService._init();

  // User operations
  Future<UserInfo?> getCurrentUser() async {
    return await _db.getUserInfo();
  }

  Future<UserInfo> saveUser(UserInfo userInfo) async {
    return await _db.createUserInfo(userInfo);
  }

  Future<void> updateUser(UserInfo userInfo) async {
    await _db.updateUserInfo(userInfo);
  }

  Future<void> deleteUser() async {
    await _db.deleteUserInfo();
  }

  // Attendance operations
  Future<AttendanceLog> createAttendance({
    required String checkInTime,
    required String checkOutTime,
    required String date,
    required String location,
    required String selfiePath,
    required String imei,
    int? wid,
    String? flag,
  }) async {
    final log = AttendanceLog(
      checkInTime: checkInTime,
      checkOutTime: checkOutTime,
      date: date,
      location: location,
      selfiePath: selfiePath,
      imei: imei,
      wid: wid,
      flag: flag ?? '',
    );
    return await _db.createAttendanceLog(log);
  }

  Future<List<AttendanceLog>> getAttendanceHistory() async {
    return await _db.getAllAttendanceLogs();
  }

  Future<void> updateAttendance(AttendanceLog log) async {
    await _db.updateAttendanceLog(log);
  }

  // Selfie file management
  Future<String> saveSelfieToLocal(String sourcePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final selfiesDir = Directory('${directory.path}/selfies');

      if (!await selfiesDir.exists()) {
        await selfiesDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'selfie_$timestamp.jpg';
      final targetPath = '${selfiesDir.path}/$fileName';

      final sourceFile = File(sourcePath);
      await sourceFile.copy(targetPath);

      return targetPath;
    } catch (e) {
      print('Error saving selfie: $e');
      rethrow;
    }
  }

  Future<void> deleteSelfie(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting selfie: $e');
    }
  }

  // Supervisor operations
  Future<List<WorkerList>> getWorkerList() async {
    return await _db.getAllWorkers();
  }

  Future<List<AttendanceHistory>> getAttendanceHistoryForWorker(
    int workerId,
  ) async {
    return await _db.getAttendanceHistoryByWorker(workerId);
  }

  Future<List<AttendanceHistory>> getAllAttendanceHistory() async {
    return await _db.getAllAttendanceHistory();
  }

  Future<void> updateWorkerWage(int workerId, int newWage) async {
    final workers = await _db.getAllWorkers();
    final worker = workers.firstWhere((w) => w.workerId == workerId);
    final updatedWorker = WorkerList(
      localId: worker.localId,
      workerId: worker.workerId,
      workerName: worker.workerName,
      workerWage: newWage,
      workerHours: worker.workerHours,
      workerLastsync: worker.workerLastsync,
      isSynced: false,
    );
    await _db.updateWorkerList(updatedWorker);
  }

  Future<void> clearAllData() async {
    await _db.clearAllData();
  }

  // Site Info operations
  Future<void> saveSiteInfo(SiteInfo site) async {
    await _db.createSiteInfo(site);
  }

  Future<SiteInfo?> getSiteInfo(int siteId) async {
    return await _db.getSiteInfo(siteId);
  }

  // Site Log operations
  Future<void> saveSiteLog(SiteLog log) async {
    await _db.createSiteLog(log);
  }

  Future<List<SiteLog>> getSiteLogs() async {
    return await _db.getAllSiteLogs();
  }
}
