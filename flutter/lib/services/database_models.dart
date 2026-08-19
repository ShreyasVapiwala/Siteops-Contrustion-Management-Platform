class UserInfo {
  final int? localId;
  final String name;
  final String deviceId;
  final String phone;
  final String selfieUrl;
  final String role;
  final int wage;
  final int trustScore;
  final int totalHours;
  final int siteId;
  final bool isSynced;
  final String faceEmbeddings; // JSON string of List<List<double>>

  UserInfo({
    this.localId,
    required this.name,
    required this.deviceId,
    required this.phone,
    required this.selfieUrl,
    required this.role,
    required this.wage,
    required this.trustScore,
    required this.totalHours,
    required this.siteId,
    this.isSynced = false,
    this.faceEmbeddings = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'name': name,
      'deviceId': deviceId,
      'phone': phone,
      'selfieUrl': selfieUrl,
      'role': role,
      'wage': wage,
      'trustScore': trustScore,
      'totalHours': totalHours,
      'siteId': siteId,
      'isSynced': isSynced ? 1 : 0,
      'faceEmbeddings': faceEmbeddings,
    };
  }

  factory UserInfo.fromMap(Map<String, dynamic> map) {
    return UserInfo(
      localId: map['localId'] as int?,
      name: map['name'] as String,
      deviceId: map['deviceId'] as String,
      phone: map['phone'] as String,
      selfieUrl: map['selfieUrl'] as String,
      role: map['role'] as String,
      wage: map['wage'] as int,
      trustScore: map['trustScore'] as int,
      totalHours: map['totalHours'] as int,
      siteId: map['siteId'] as int,
      isSynced: map['isSynced'] == 1,
      faceEmbeddings: map['faceEmbeddings'] as String? ?? '',
    );
  }

  UserInfo copyWith({
    int? localId,
    String? name,
    String? deviceId,
    String? phone,
    String? selfieUrl,
    String? role,
    int? wage,
    int? trustScore,
    int? totalHours,
    int? siteId,
    bool? isSynced,
    String? faceEmbeddings,
  }) {
    return UserInfo(
      localId: localId ?? this.localId,
      name: name ?? this.name,
      deviceId: deviceId ?? this.deviceId,
      phone: phone ?? this.phone,
      selfieUrl: selfieUrl ?? this.selfieUrl,
      role: role ?? this.role,
      wage: wage ?? this.wage,
      trustScore: trustScore ?? this.trustScore,
      totalHours: totalHours ?? this.totalHours,
      siteId: siteId ?? this.siteId,
      isSynced: isSynced ?? this.isSynced,
      faceEmbeddings: faceEmbeddings ?? this.faceEmbeddings,
    );
  }
}

class AttendanceLog {
  final int? localId;
  final String checkInTime;
  final String checkOutTime;
  final String date;
  final String location;
  final String selfiePath;
  final int? wid;
  final String flag;
  final String imei;
  final int fraudScore;
  final bool isSynced;

  AttendanceLog({
    this.localId,
    required this.checkInTime,
    required this.checkOutTime,
    required this.date,
    required this.location,
    required this.selfiePath,
    this.wid,
    this.flag = '',
    required this.imei,
    this.fraudScore = 0,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'checkInTime': checkInTime,
      'checkOutTime': checkOutTime,
      'date': date,
      'location': location,
      'selfiePath': selfiePath,
      'wid': wid,
      'flag': flag,
      'imei': imei,
      'fraudScore': fraudScore,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory AttendanceLog.fromMap(Map<String, dynamic> map) {
    return AttendanceLog(
      localId: map['localId'] as int?,
      checkInTime: map['checkInTime'] as String,
      checkOutTime: map['checkOutTime'] as String,
      date: map['date'] as String,
      location: map['location'] as String,
      selfiePath: map['selfiePath'] as String,
      wid: map['wid'] as int?,
      flag: map['flag'] as String? ?? '',
      imei: map['imei'] as String,
      fraudScore: map['fraudScore'] as int,
      isSynced: map['isSynced'] == 1,
    );
  }

  AttendanceLog copyWith({
    int? localId,
    String? checkInTime,
    String? checkOutTime,
    String? date,
    String? location,
    String? selfiePath,
    int? wid,
    String? flag,
    String? imei,
    int? fraudScore,
    bool? isSynced,
  }) {
    return AttendanceLog(
      localId: localId ?? this.localId,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      date: date ?? this.date,
      location: location ?? this.location,
      selfiePath: selfiePath ?? this.selfiePath,
      wid: wid ?? this.wid,
      flag: flag ?? this.flag,
      imei: imei ?? this.imei,
      fraudScore: fraudScore ?? this.fraudScore,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

// Supervisor-only models
class WorkerList {
  final int? localId;
  final int workerId;
  final String workerName;
  final int workerWage;
  final int workerHours;
  final String workerLastsync;
  final bool isSynced;

  WorkerList({
    this.localId,
    required this.workerId,
    required this.workerName,
    required this.workerWage,
    required this.workerHours,
    required this.workerLastsync,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'workerId': workerId,
      'workerName': workerName,
      'workerWage': workerWage,
      'workerHours': workerHours,
      'workerLastsync': workerLastsync,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory WorkerList.fromMap(Map<String, dynamic> map) {
    return WorkerList(
      localId: map['localId'] as int?,
      workerId: map['workerId'] as int,
      workerName: map['workerName'] as String,
      workerWage: map['workerWage'] as int,
      workerHours: map['workerHours'] as int,
      workerLastsync: map['workerLastsync'] as String,
      isSynced: map['isSynced'] == 1,
    );
  }
}

class AttendanceHistory {
  final int? localId;
  final int workerId;
  final String workerName;
  final String inTime;
  final String outTime;
  final String flag;
  final bool isSynced;

  AttendanceHistory({
    this.localId,
    required this.workerId,
    required this.workerName,
    required this.inTime,
    required this.outTime,
    required this.flag,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'workerId': workerId,
      'workerName': workerName,
      'inTime': inTime,
      'outTime': outTime,
      'flag': flag,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory AttendanceHistory.fromMap(Map<String, dynamic> map) {
    return AttendanceHistory(
      localId: map['localId'] as int?,
      workerId: map['workerId'] as int,
      workerName: map['workerName'] as String,
      inTime: map['inTime'] as String,
      outTime: map['outTime'] as String,
      flag: map['flag'] as String,
      isSynced: map['isSynced'] == 1,
    );
  }
}

class SiteInfo {
  final int siteId;
  final String siteName;
  final double latitude;
  final double longitude;
  final double radius;

  SiteInfo({
    required this.siteId,
    required this.siteName,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });

  Map<String, dynamic> toMap() {
    return {
      'siteId': siteId,
      'siteName': siteName,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    };
  }

  factory SiteInfo.fromMap(Map<String, dynamic> map) {
    return SiteInfo(
      siteId: map['siteId'] as int,
      siteName: map['siteName'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      radius: map['radius'] as double,
    );
  }
}

class SiteLog {
  final int? localId;
  final String imagePath;
  final String label;
  final String timestamp;
  final double latitude;
  final double longitude;

  SiteLog({
    this.localId,
    required this.imagePath,
    required this.label,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'localId': localId,
      'imagePath': imagePath,
      'label': label,
      'timestamp': timestamp,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory SiteLog.fromMap(Map<String, dynamic> map) {
    return SiteLog(
      localId: map['localId'] as int?,
      imagePath: map['imagePath'] as String,
      label: map['label'] as String,
      timestamp: map['timestamp'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
    );
  }
}
