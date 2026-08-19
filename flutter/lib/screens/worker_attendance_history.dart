import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hack_fusion/services/database_service.dart';
import 'package:hack_fusion/services/database_models.dart';

class WorkerAttendanceHistory extends StatefulWidget {
  const WorkerAttendanceHistory({super.key});

  @override
  State<WorkerAttendanceHistory> createState() => _WorkerAttendanceHistoryState();
}

class _WorkerAttendanceHistoryState extends State<WorkerAttendanceHistory> {
  List<AttendanceLog> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final logs = await DatabaseService.instance.getAttendanceHistory();
    if (mounted) {
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Attendance History",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF335CC1),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
            ? const Center(child: Text("No attendance records found"))
            : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final item = _logs[index];
                return _attendanceCard(item);
              },
            ),
    );
  }

  Widget _attendanceCard(AttendanceLog log) {
    // Flag logic can be updated based on verification status from backend if synced
    // For now, simple logic or just 'Verified' if synced
    final status =
        log.flag.isNotEmpty ? "Flagged" : (log.isSynced ? "Verified" : "Pending Sync");
    final isVerified = status == "Verified";
    final isFlagged = status == "Flagged";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// DATE + STATUS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(log.date),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _statusChip(status, isVerified, isFlagged),
            ],
          ),

          const SizedBox(height: 12),

          /// TIME DETAILS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _timeColumn("Check In", log.checkInTime),
              _timeColumn("Check Out", log.checkOutTime.isEmpty ? "--:--" : log.checkOutTime),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Widget _timeColumn(String title, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          time,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _statusChip(String label, bool verified, bool flagged) {
    Color bg;
    Color fg;

    if (verified) {
      bg = Colors.green.shade100;
      fg = Colors.green;
    } else if (flagged) {
      bg = Colors.red.shade100;
      fg = Colors.red;
    } else {
      bg = Colors.orange.shade100;
      fg = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}
