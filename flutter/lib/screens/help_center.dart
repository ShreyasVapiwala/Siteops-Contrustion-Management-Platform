import 'package:flutter/material.dart';
import '../services/database_service.dart';

// Screens
import 'worker_home_screen.dart';
import 'supervisor_home_screen.dart';
import 'worker_attendance_history.dart';
import 'worker_profile_page.dart';
import 'supervisor_profile_page.dart';
import 'material_usage_page.dart';
import 'settings_page.dart';
import 'login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HelpCenter());
  }
}

class HelpCenter extends StatefulWidget {
  const HelpCenter({super.key});

  @override
  _HelpCenterState createState() => _HelpCenterState();
}

class _HelpCenterState extends State<HelpCenter> {
  final List<Map<String, dynamic>> _chatMessages = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  String? _userRole;

  final List<String> _suggestedQuestions = [
    "Navigate to Attendance",
    "How to Check In?",
    "Check my Wages",
    "What is Trust Score?",
    "Sync Data",
    "View Materials",
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final userInfo = await DatabaseService.instance.getCurrentUser();
    setState(() {
      _userRole = userInfo?.role;
    });

    _addSystemMessage(
      'Hello! I am your offline ShramSetu assistant. I can help with Attendance, Wages, Profile, Materials, and more. How can I assist you?',
    );

    for (var question in _suggestedQuestions) {
      _chatMessages.add({
        'sender': 'bot',
        'message': question,
        'type': 'suggestion',
      });
    }
  }

  void _addSystemMessage(String message) {
    setState(() {
      _chatMessages.add({'sender': 'bot', 'message': message, 'type': 'text'});
    });
  }

  void _addMessage(String text, {bool isTyped = false}) {
    setState(() {
      _chatMessages.add({'sender': 'user', 'message': text, 'type': 'text'});
    });

    _scrollToBottom();
    _processQuery(text);

    if (isTyped) {
      _textController.clear();
    }
  }

  void _processQuery(String query) {
    String lowerQuery = query.toLowerCase();
    String responseText = "";
    Widget? targetScreen;
    String? buttonLabel;

    // --- NAVIGATION & FEATURES ---

    // 1. Attendance / History
    if (lowerQuery.contains('attendance') ||
        lowerQuery.contains('history') ||
        lowerQuery.contains('record') ||
        lowerQuery.contains('log')) {
      if (_userRole == 'worker') {
        responseText =
            "You can view your detailed attendance history, including check-in/out times.";
        targetScreen = const WorkerAttendanceHistory();
        buttonLabel = "View My History";
      } else if (_userRole == 'supervisor') {
        responseText =
            "You can view attendance logs for all workers assigned to your site from the dashboard.";
        targetScreen = const SupervisorHomeScreen();
        buttonLabel = "Go to Dashboard";
      } else {
        responseText = "Please login to view attendance records.";
        targetScreen = const LoginPage();
        buttonLabel = "Go to Login";
      }
    }
    // 2. Profile / Account / Personal Info
    else if (lowerQuery.contains('profile') ||
        lowerQuery.contains('account') ||
        lowerQuery.contains('details') ||
        lowerQuery.contains('info')) {
      if (_userRole == 'worker') {
        responseText =
            "Your profile contains your statistics, trust score, and personal details.";
        targetScreen = const WorkerProfilePage();
        buttonLabel = "My Profile";
      } else if (_userRole == 'supervisor') {
        responseText = "Manage your supervisor profile and site details.";
        targetScreen = const SupervisorProfilePage();
        buttonLabel = "My Profile";
      } else {
        responseText = "Please login to access your profile.";
        targetScreen = const LoginPage();
        buttonLabel = "Go to Login";
      }
    }
    // 3. Wages / Salary / Earnings / Money
    else if (lowerQuery.contains('wage') ||
        lowerQuery.contains('salary') ||
        lowerQuery.contains('earn') ||
        lowerQuery.contains('money') ||
        lowerQuery.contains('pay')) {
      if (_userRole == 'worker') {
        responseText =
            "Your wages are calculated based on your hourly rate and total hours worked. Check your total earnings in your profile.";
        targetScreen = const WorkerProfilePage();
        buttonLabel = "Check Earnings";
      } else if (_userRole == 'supervisor') {
        responseText =
            "You can manage worker wages and view their total earnings from the worker list.";
        targetScreen = const SupervisorHomeScreen();
        buttonLabel = "Manage Workers";
      } else {
        responseText = "Please login to view wage information.";
      }
    }
    // 4. Trust Score / Reliability
    else if (lowerQuery.contains('trust') ||
        lowerQuery.contains('score') ||
        lowerQuery.contains('rating') ||
        lowerQuery.contains('reliab')) {
      if (_userRole == 'worker') {
        responseText =
            "Your Trust Score reflects your attendance reliability. High scores may lead to better opportunities!";
        targetScreen = const WorkerProfilePage();
        buttonLabel = "Check Trust Score";
      } else {
        responseText =
            "Trust Scores help track worker reliability. You can view them in the worker details.";
      }
    }
    // 5. Materials / Inventory / Stock
    else if (lowerQuery.contains('material') ||
        lowerQuery.contains('stock') ||
        lowerQuery.contains('inventory') ||
        lowerQuery.contains('supply')) {
      if (_userRole == 'supervisor') {
        responseText =
            "You can track material usage, add new stock, and monitor inventory levels.";
        targetScreen = const MaterialUsagePage();
        buttonLabel = "Manage Materials";
      } else {
        responseText =
            "Material management is restricted to supervisors. Workers cannot access this feature.";
      }
    }
    // 6. Check-in / Check-out / Start / End
    else if (lowerQuery.contains('check') ||
        lowerQuery.contains('start') ||
        lowerQuery.contains('end') ||
        lowerQuery.contains('mark')) {
      if (_userRole == 'worker') {
        responseText =
            "To check in, go to the Home screen, ensure you are at the site, and take a selfie.";
        targetScreen = const WorkerHomeScreen();
        buttonLabel = "Go to Check-In";
      } else if (_userRole == 'supervisor') {
        responseText = "You can monitor live check-ins from your dashboard.";
        targetScreen = const SupervisorHomeScreen();
        buttonLabel = "Go to Dashboard";
      } else {
        responseText = "Please login to perform check-in/out.";
        targetScreen = const LoginPage();
        buttonLabel = "Go to Login";
      }
    }
    // 7. Sync / Internet / Offline / Data
    else if (lowerQuery.contains('sync') ||
        lowerQuery.contains('net') ||
        lowerQuery.contains('data') ||
        lowerQuery.contains('offline')) {
      responseText =
          "ShramSetu works offline! Your data is saved locally and automatically syncs when you connect to the internet.";
    }
    // 8. Location / Geofence / Site
    else if (lowerQuery.contains('location') ||
        lowerQuery.contains('geo') ||
        lowerQuery.contains('map') ||
        lowerQuery.contains('site')) {
      responseText =
          "Check-in is only allowed within the designated construction site area. Ensure your GPS is on.";
    }
    // 9. Face / Selfie / Photo / Camera
    else if (lowerQuery.contains('face') ||
        lowerQuery.contains('selfie') ||
        lowerQuery.contains('photo') ||
        lowerQuery.contains('camera')) {
      responseText =
          "A clear face selfie is required for identity verification during every check-in and check-out.";
    }
    // 10. Flagged / Issue / Dispute / Compliant
    else if (lowerQuery.contains('flag') ||
        lowerQuery.contains('issue') ||
        lowerQuery.contains('wrong') ||
        lowerQuery.contains('error')) {
      if (_userRole == 'worker') {
        responseText =
            "If your attendance is flagged (e.g., location mismatch), please contact your supervisor to resolve it.";
      } else {
        responseText =
            "You can review flagged attendance records and resolve disputes in the Attendance Review section.";
        targetScreen = const SupervisorHomeScreen();
        buttonLabel = "Review Attendance";
      }
    }
    // 11. Settings / Logout / Password
    else if (lowerQuery.contains('setting') ||
        lowerQuery.contains('logout') ||
        lowerQuery.contains('pass') ||
        lowerQuery.contains('theme')) {
      responseText =
          "You can change settings, theme, or logout from the Settings menu.";
      targetScreen = const SettingsPage();
      buttonLabel = "Open Settings";
    }
    // 12. Home / Dashboard
    else if (lowerQuery.contains('home') ||
        lowerQuery.contains('dash') ||
        lowerQuery.contains('main')) {
      if (_userRole == 'worker') {
        responseText = "Going to your Home Dashboard.";
        targetScreen = const WorkerHomeScreen();
        buttonLabel = "Go Home";
      } else {
        responseText = "Going to Supervisor Dashboard.";
        targetScreen = const SupervisorHomeScreen();
        buttonLabel = "Go Home";
      }
    }
    // Default Fallback
    else {
      responseText =
          "I can help with Attendance, Wages, Profile, Materials, Syncing, and more. Try asking 'Check my wages' or 'How to sync data'.";
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _chatMessages.add({
            'sender': 'bot',
            'message': responseText,
            'type': 'text',
          });
          if (targetScreen != null) {
            _chatMessages.add({
              'sender': 'bot',
              'message': 'NAV_ACTION',
              'type': 'action',
              'label': buttonLabel,
              'screen': targetScreen,
            });
          }
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF335CC1),
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Help & Navigation",
          style: TextStyle(
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(screenWidth * 0.04),
                itemCount: _chatMessages.length,
                itemBuilder: (context, index) {
                  final message = _chatMessages[index];
                  final isUser = message['sender'] == 'user';
                  final messageType = message['type'];

                  if (messageType == 'suggestion') {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => _addMessage(message['message']),
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF335CC1).withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            message['message'],
                            style: const TextStyle(
                              color: Color(0xFF335CC1),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  } else if (messageType == 'action') {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8, left: 8),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (message['screen'] != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => message['screen'],
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: Text(message['label'] ?? "Open"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF335CC1),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: screenWidth * 0.75),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF335CC1) : Colors.white,
                        borderRadius: BorderRadius.circular(16).copyWith(
                          bottomRight: isUser
                              ? Radius.zero
                              : const Radius.circular(16),
                          bottomLeft: !isUser
                              ? Radius.zero
                              : const Radius.circular(16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        message['message'],
                        style: TextStyle(
                          color: isUser ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: "Type 'wages', 'sync', 'attendance'...",
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          _addMessage(value.trim(), isTyped: true);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF335CC1),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        if (_textController.text.trim().isNotEmpty) {
                          _addMessage(
                            _textController.text.trim(),
                            isTyped: true,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
