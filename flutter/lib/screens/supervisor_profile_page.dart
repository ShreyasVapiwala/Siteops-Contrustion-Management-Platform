import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:hack_fusion/services/database_service.dart';
import 'package:hack_fusion/services/database_models.dart';

import 'package:hack_fusion/screens/settings_page.dart';
import 'package:hack_fusion/screens/login_page.dart';
import 'package:hack_fusion/screens/help_center.dart';

class SupervisorProfilePage extends StatefulWidget {
  const SupervisorProfilePage({super.key});

  @override
  State<SupervisorProfilePage> createState() => _SupervisorProfilePageState();
}

class _SupervisorProfilePageState extends State<SupervisorProfilePage> {
  UserInfo? _userInfo;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final info = await DatabaseService.instance.getCurrentUser();
    if (mounted) {
      setState(() {
        _userInfo = info;
      });
    }
  }

  Future<void> _logoutUser() async {
    bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF335CC1),
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();
      await DatabaseService.instance.clearAllData(); // Clear SQLite data
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildInfoCard(),
                  const SizedBox(height: 20),
                  _buildSettingsCard(context),
                  const SizedBox(height: 30),
                  _buildFooter(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF335CC1),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 30),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Placeholder for balance or leading icon if needed, using generic empty SizedBox for centering
                  const SizedBox(width: 48), 
                  const Text(
                    "My Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: _logoutUser,
                    tooltip: 'Logout',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: const Color(0xFFEEEEEE),
                backgroundImage: _userInfo?.selfieUrl != null &&
                        _userInfo!.selfieUrl.isNotEmpty
                    ? FileImage(File(_userInfo!.selfieUrl))
                    : null,
                child: _userInfo?.selfieUrl == null ||
                        _userInfo!.selfieUrl.isEmpty
                    ? const Icon(Icons.person, size: 60, color: Colors.grey)
                    : null,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              _userInfo?.name ?? 'User',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _userInfo?.role.toUpperCase() ?? "SUPERVISOR",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow(Icons.phone, "Phone", _userInfo?.phone ?? "N/A"),
            const Divider(),
            _buildInfoRow(Icons.badge, "Role", _userInfo?.role.toUpperCase() ?? "SUPERVISOR"),
            const Divider(),
            _buildInfoRow(Icons.perm_device_information, "Device ID", _userInfo?.deviceId ?? "N/A"),
            const Divider(),
            _buildInfoRow(
              Icons.location_on,
              "Site ID",
              _userInfo?.siteId.toString() ?? "N/A",
              isEditable: _userInfo?.role.toLowerCase() == 'supervisor',
              onEdit: () => _showEditSiteIdDialog(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditSiteIdDialog() async {
    final controller =
        TextEditingController(text: _userInfo?.siteId.toString());
    final newSiteId = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Site ID'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Site ID'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF335CC1),
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newSiteId != null && _userInfo != null) {
      final updatedUser =
          _userInfo!.copyWith(siteId: newSiteId, isSynced: false);
      await DatabaseService.instance.updateUser(updatedUser);
      _loadProfile();
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {bool isEditable = false, VoidCallback? onEdit}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF413253), size: 20),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          if (isEditable)
            IconButton(
              icon: const Icon(Icons.edit, size: 18, color: Color(0xFF335CC1)),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: Column(
        children: [
          _buildListTile(
            Icons.help_outline,
            'Help Center',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HelpCenter()),
            ),
          ),
          const Divider(height: 1),
          _buildListTile(
            Icons.settings_outlined,
            'Accounts & Settings',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF413253).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF413253), size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _footerLink("Terms & Conditions", () {}),
            const Text("   •   ", style: TextStyle(color: Colors.grey)),
            _footerLink("Privacy Policy", () {}),
          ],
        ),
        const SizedBox(height: 15),
        const Text(
          "App Version: V.0.0.1",
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _footerLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
