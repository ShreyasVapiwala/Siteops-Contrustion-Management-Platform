import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hackfusion.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const boolType = 'INTEGER NOT NULL';

    // UserInfo table
    await db.execute('''
      CREATE TABLE userInfo (
        localId $idType,
        name $textType,
        deviceId $textType,
        phone $textType,
        selfieUrl $textType,
        role $textType,
        wage $intType,
        trustScore $intType,
        totalHours $intType,
        siteId $intType,
        isSynced $boolType,
        faceEmbeddings TEXT
      )
    ''');

    // AttendanceLog table
    await db.execute('''
      CREATE TABLE attendanceLog (
        localId $idType,
        checkInTime $textType,
        checkOutTime $textType,
        date $textType,
        location $textType,
        selfiePath $textType,
        wid INTEGER,
        flag $textType,
        imei $textType,
        fraudScore $intType,
        isSynced $boolType
      )
    ''');

    // WorkerList table (supervisor only)
    await db.execute('''
      CREATE TABLE workerList (
        localId $idType,
        workerId $intType,
        workerName $textType,
        workerWage $intType,
        workerHours $intType,
        workerLastsync $textType,
        isSynced $boolType
      )
    ''');

    // AttendanceHistory table (supervisor only)
    await db.execute('''
      CREATE TABLE attendanceHistory (
        localId $idType,
        workerId $intType,
        workerName $textType,
        inTime $textType,
        outTime $textType,
        flag $textType,
        isSynced $boolType
      )
    ''');

    // Sites table (for geofencing)
    await db.execute('''
      CREATE TABLE sites (
        siteId $intType,
        siteName $textType,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        radius REAL NOT NULL,
        PRIMARY KEY (siteId)
      )
    ''');

    // SiteLog table
    await db.execute('''
      CREATE TABLE siteLog (
        localId $idType,
        imagePath $textType,
        label $textType,
        timestamp $textType,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';

      await db.execute('''
        CREATE TABLE IF NOT EXISTS siteLog (
          localId $idType,
          imagePath $textType,
          label $textType,
          timestamp $textType,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL
        )
      ''');
    }
  }

  // UserInfo CRUD operations
  Future<UserInfo> createUserInfo(UserInfo userInfo) async {
    final db = await instance.database;
    final id = await db.insert('userInfo', userInfo.toMap());
    return userInfo.copyWith(localId: id);
  }

  Future<UserInfo?> getUserInfo() async {
    final db = await instance.database;
    final maps = await db.query('userInfo', limit: 1);
    if (maps.isNotEmpty) {
      return UserInfo.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUserInfo(UserInfo userInfo) async {
    final db = await instance.database;
    return db.update(
      'userInfo',
      userInfo.toMap(),
      where: 'localId = ?',
      whereArgs: [userInfo.localId],
    );
  }

  Future<int> deleteUserInfo() async {
    final db = await instance.database;
    return await db.delete('userInfo');
  }

  // AttendanceLog CRUD operations
  Future<AttendanceLog> createAttendanceLog(AttendanceLog log) async {
    final db = await instance.database;
    final id = await db.insert('attendanceLog', log.toMap());
    return log.copyWith(localId: id);
  }

  Future<List<AttendanceLog>> getAllAttendanceLogs() async {
    final db = await instance.database;
    final result = await db.query('attendanceLog', orderBy: 'date DESC');
    return result.map((json) => AttendanceLog.fromMap(json)).toList();
  }

  Future<List<AttendanceLog>> getUnsyncedAttendanceLogs() async {
    final db = await instance.database;
    final result = await db.query(
      'attendanceLog',
      where: 'isSynced = ?',
      whereArgs: [0],
    );
    return result.map((json) => AttendanceLog.fromMap(json)).toList();
  }

  Future<int> updateAttendanceLog(AttendanceLog log) async {
    final db = await instance.database;
    return db.update(
      'attendanceLog',
      log.toMap(),
      where: 'localId = ?',
      whereArgs: [log.localId],
    );
  }

  Future<int> deleteAttendanceLog(int id) async {
    final db = await instance.database;
    return await db.delete(
      'attendanceLog',
      where: 'localId = ?',
      whereArgs: [id],
    );
  }

  // WorkerList CRUD operations (supervisor only)
  Future<WorkerList> createWorkerList(WorkerList worker) async {
    final db = await instance.database;
    final id = await db.insert('workerList', worker.toMap());
    return WorkerList(
      localId: id,
      workerId: worker.workerId,
      workerName: worker.workerName,
      workerWage: worker.workerWage,
      workerHours: worker.workerHours,
      workerLastsync: worker.workerLastsync,
      isSynced: worker.isSynced,
    );
  }

  Future<List<WorkerList>> getAllWorkers() async {
    final db = await instance.database;
    final result = await db.query('workerList');
    return result.map((json) => WorkerList.fromMap(json)).toList();
  }

  Future<int> updateWorkerList(WorkerList worker) async {
    final db = await instance.database;
    return db.update(
      'workerList',
      worker.toMap(),
      where: 'localId = ?',
      whereArgs: [worker.localId],
    );
  }

  Future<int> deleteWorkerList(int id) async {
    final db = await instance.database;
    return await db.delete('workerList', where: 'localId = ?', whereArgs: [id]);
  }

  // AttendanceHistory CRUD operations (supervisor only)
  Future<AttendanceHistory> createAttendanceHistory(
    AttendanceHistory history,
  ) async {
    final db = await instance.database;
    final id = await db.insert('attendanceHistory', history.toMap());
    return AttendanceHistory(
      localId: id,
      workerId: history.workerId,
      workerName: history.workerName,
      inTime: history.inTime,
      outTime: history.outTime,
      flag: history.flag,
      isSynced: history.isSynced,
    );
  }

  Future<List<AttendanceHistory>> getAttendanceHistoryByWorker(
    int workerId,
  ) async {
    final db = await instance.database;
    final result = await db.query(
      'attendanceHistory',
      where: 'workerId = ?',
      whereArgs: [workerId],
      orderBy: 'inTime DESC',
    );
    return result.map((json) => AttendanceHistory.fromMap(json)).toList();
  }

  Future<List<AttendanceHistory>> getAllAttendanceHistory() async {
    final db = await instance.database;
    final result = await db.query('attendanceHistory', orderBy: 'inTime DESC');
    return result.map((json) => AttendanceHistory.fromMap(json)).toList();
  }

  Future<int> updateAttendanceHistory(AttendanceHistory history) async {
    final db = await instance.database;
    return db.update(
      'attendanceHistory',
      history.toMap(),
      where: 'localId = ?',
      whereArgs: [history.localId],
    );
  }

  // Batch operations for sync
  Future<void> markAttendanceAsSynced(int localId) async {
    final db = await instance.database;
    await db.update(
      'attendanceLog',
      {'isSynced': 1},
      where: 'localId = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markUserInfoAsSynced() async {
    final db = await instance.database;
    await db.update('userInfo', {'isSynced': 1});
  }

  Future<void> clearAllData() async {
    final db = await instance.database;
    await db.delete('userInfo');
    await db.delete('attendanceLog');
    await db.delete('workerList');
    await db.delete('attendanceHistory');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  // SiteInfo CRUD operations
  Future<void> createSiteInfo(SiteInfo site) async {
    final db = await instance.database;
    await db.insert(
      'sites',
      site.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<SiteInfo?> getSiteInfo(int siteId) async {
    final db = await instance.database;
    final maps = await db.query(
      'sites',
      where: 'siteId = ?',
      whereArgs: [siteId],
    );
    if (maps.isNotEmpty) {
      return SiteInfo.fromMap(maps.first);
    }
    return null;
  }

  // SiteLog CRUD operations
  Future<SiteLog> createSiteLog(SiteLog log) async {
    final db = await instance.database;
    final id = await db.insert('siteLog', log.toMap());
    return SiteLog(
      localId: id,
      imagePath: log.imagePath,
      label: log.label,
      timestamp: log.timestamp,
      latitude: log.latitude,
      longitude: log.longitude,
    );
  }

  Future<List<SiteLog>> getAllSiteLogs() async {
    final db = await instance.database;
    final result = await db.query('siteLog', orderBy: 'timestamp DESC');
    return result.map((json) => SiteLog.fromMap(json)).toList();
  }
}
