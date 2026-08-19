import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hack_fusion/services/database_service.dart';
import 'package:hack_fusion/services/database_models.dart';
import 'package:hack_fusion/services/sync_service.dart';

class SupervisorHomePage extends StatefulWidget {
  const SupervisorHomePage({super.key});

  @override
  State<SupervisorHomePage> createState() => _SupervisorHomePageState();
}

class _SupervisorHomePageState extends State<SupervisorHomePage> {
  List<WorkerList> _workers = [];
  bool _isLoading = true;
  UserInfo? currentUser;
  SiteInfo? currentSite;
  int _presentCount = 0;
  int _absentCount = 0;
  int _flaggedCount = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadUserData();
    await _fetchWorkers();
    await _fetchTodayAttendance();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    final user = await DatabaseService.instance.getCurrentUser();
    if (user != null && user.siteId != 0) {
      await SyncService.instance.syncWorkerList(user.siteId);
      await SyncService.instance.syncSiteInfo(user.siteId);
    }
    await _loadUserData();
    await _fetchWorkers();
    await _fetchTodayAttendance();
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadUserData() async {
    final user = await DatabaseService.instance.getCurrentUser();
    if (user != null) {
      final site = await DatabaseService.instance.getSiteInfo(user.siteId);
      if (mounted) {
        setState(() {
          currentUser = user;
          currentSite = site;
        });
      }
    }
  }

  Future<void> _fetchWorkers() async {
    final workers = await DatabaseService.instance.getWorkerList();
    if (mounted) {
      setState(() {
        _workers = workers;
        _isLoading = false;
      });
      // If no workers found locally, try to refresh from server
      if (workers.isEmpty && currentUser != null && currentUser!.siteId != 0) {
        _refreshData();
      }
    }
  }

  Future<void> _fetchTodayAttendance() async {
    final allAttendance = await DatabaseService.instance
        .getAllAttendanceHistory();
    final today = DateTime.now();
    final todayStr =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    // Filter today's attendance (check if inTime contains today's date)
    final todayLogs = allAttendance
        .where((log) => log.inTime.contains(todayStr))
        .toList();

    // Get unique worker IDs who checked in today
    final checkedInWorkerIds = todayLogs.map((log) => log.workerId).toSet();

    // Count flagged attendance (flag field is a String, check if it's not empty or "false")
    final flaggedLogs = todayLogs
        .where(
          (log) => log.flag.isNotEmpty && log.flag.toLowerCase() != 'false',
        )
        .toList();

    if (mounted) {
      setState(() {
        _presentCount = checkedInWorkerIds.length;
        _absentCount = _workers.length - _presentCount;
        _flaggedCount = flaggedLogs.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Supervisor Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF335CC1),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔹 SUPERVISOR INFO
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: const Color(0xFF335CC1),
                            backgroundImage:
                                currentUser?.selfieUrl != null &&
                                    currentUser!.selfieUrl.isNotEmpty
                                ? FileImage(File(currentUser!.selfieUrl))
                                : null,
                            child:
                                currentUser?.selfieUrl == null ||
                                    currentUser!.selfieUrl.isEmpty
                                ? const Icon(
                                    Icons.person,
                                    size: 35,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentUser?.name ?? "Supervisor",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Role: ${currentUser?.role.toUpperCase() ?? 'SUPERVISOR'}",
                                  style: const TextStyle(
                                    color: Colors.grey,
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

                    /// 🔹 SITE OVERVIEW
                    if (currentSite != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF335CC1),
                              const Color(0xFF335CC1).withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_city,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Site Information",
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        currentSite!.siteName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _siteInfoItem(
                                    Icons.gps_fixed,
                                    "Geofence Radius",
                                    "${currentSite!.radius.toInt()}m",
                                  ),
                                ),
                                Expanded(
                                  child: _siteInfoItem(
                                    Icons.pin_drop,
                                    "Location",
                                    "${currentSite!.latitude.toStringAsFixed(2)}, ${currentSite!.longitude.toStringAsFixed(2)}",
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    /// 🔹 TODAY'S ATTENDANCE
                    const Text(
                      "Today's Attendance",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            Icons.check_circle,
                            "Present",
                            "$_presentCount",
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            Icons.cancel,
                            "Absent",
                            "$_absentCount",
                            Colors.red,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            Icons.flag,
                            "Flagged",
                            "$_flaggedCount",
                            Colors.orange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// 🔹 QUICK STATS
                    const Text(
                      "Quick Stats",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            Icons.people,
                            "Total Workers",
                            "${_workers.length}",
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            Icons.access_time,
                            "Total Hours",
                            "${_workers.fold<int>(0, (sum, w) => sum + w.workerHours)}",
                            Colors.green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// 🔹 WORKER LIST HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Workers",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${_workers.length} total",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    /// 🔹 WORKER LIST
                    if (_workers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                "No workers found",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _workers.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final worker = _workers[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: const Color(
                                  0xFF335CC1,
                                ).withOpacity(0.1),
                                child: Text(
                                  worker.workerName[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFF335CC1),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                worker.workerName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${worker.workerHours} hours",
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(
                                        Icons.currency_rupee,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "₹${worker.workerWage * worker.workerHours}",
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  size: 20,
                                  color: Color(0xFF335CC1),
                                ),
                                onPressed: () => _showEditWageDialog(worker),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _showEditWageDialog(WorkerList worker) async {
    final controller = TextEditingController(
      text: worker.workerWage.toString(),
    );
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Wage for ${worker.workerName}"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Hourly Wage (₹)",
            hintText: "Enter new wage",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newWage = int.tryParse(controller.text);
              if (newWage != null) {
                await DatabaseService.instance.updateWorkerWage(
                  worker.workerId,
                  newWage,
                );
                await _fetchWorkers();
                if (context.mounted) Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF335CC1),
            ),
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// 🔹 SITE INFO ITEM WIDGET
  Widget _siteInfoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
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
