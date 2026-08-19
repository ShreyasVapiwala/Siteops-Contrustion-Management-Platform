import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'services/database_helper.dart';
import 'services/database_service.dart';
import 'services/sync_scheduler.dart';

// Screens
import 'package:hack_fusion/screens/login_page.dart';
import 'package:hack_fusion/screens/profile_setup_page.dart';
import 'package:hack_fusion/screens/worker_home_screen.dart';
import 'package:hack_fusion/screens/supervisor_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (for Auth only)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize SQLite database
  await DatabaseHelper.instance.database;
  
  // Initialize sync scheduler
  await SyncScheduler.instance.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hack Fusion',
      theme: ThemeData(
        primaryColor: const Color(0xFF413253),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<Widget> _getInitialScreen(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final bool profileCompleted = prefs.getBool('profile_completed') ?? false;

    // 🔹 If profile NOT completed → show ProfileSetup (ONLY ONCE)
    if (!profileCompleted) {
      return const ProfileSetupPage();
    }

    // 🔹 Profile completed → fetch role from SQLite
    final userInfo = await DatabaseService.instance.getCurrentUser();

    if (userInfo != null) {
      if (userInfo.role == 'worker') {
        return const WorkerHomeScreen();
      } else if (userInfo.role == 'supervisor') {
        return const SupervisorHomeScreen();
      }
    }

    // Fallback (should not happen)
    return const LoginPage();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 🔄 Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ❌ Not logged in
        if (!snapshot.hasData) {
          return const LoginPage();
        }

        // ✅ Logged in → decide where to go
        return FutureBuilder<Widget>(
          future: _getInitialScreen(snapshot.data!),
          builder: (context, screenSnapshot) {
            if (screenSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return screenSnapshot.data!;
          },
        );
      },
    );
  }
}
