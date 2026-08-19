import 'package:flutter/material.dart';
import 'package:hack_fusion/screens/worker_home_page.dart';
import 'package:hack_fusion/screens/worker_attendance_history.dart';
import 'package:hack_fusion/screens/worker_profile_page.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const WorkerHomePage(),
    const WorkerAttendanceHistory(),
    const WorkerProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildNavIcon(String asset, int index) {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        _currentIndex == index ? Colors.white : Colors.grey,
        BlendMode.srcIn,
      ),
      child: Image.asset(asset, width: 24, height: 24),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0.1, 0.0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutQuad),
                ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF335CC1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: BottomNavigationBar(
            backgroundColor: const Color(0xFF335CC1),
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: _buildNavIcon('lib/assets/icons/home.png', 0),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon('lib/assets/icons/attendance.png', 1),
                label: 'Attendance',
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon('lib/assets/icons/profile.png', 2),
                label: 'Profile',
              ),
            ],
            currentIndex: _currentIndex,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey.shade500,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
          ),
        ),
      ),
    );
  }
}
