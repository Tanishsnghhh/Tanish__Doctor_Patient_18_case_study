// ================================================================
//  lib/screens/splash_screen.dart
//  Doctor Appointment Booking App — Splash / Launch Screen
// ================================================================
//
//  PURPOSE:
//    First screen shown on app launch.  Displays branding for
//    2 seconds, then automatically navigates to LoginScreen.
//
//  UI STRUCTURE:
//    Scaffold
//    └─ Container (blue gradient background)
//       └─ Column (centered)
//          ├─ Icon          (medical cross / hospital)
//          ├─ SizedBox      (spacing)
//          ├─ Text          ("Doctor Booking")
//          ├─ SizedBox
//          └─ Text          (tagline)
//
//  NAVIGATION:
//    After 2 s → pushReplacementNamed('/login')
//    (pushReplacement so the user can't go "back" to the splash)
// ================================================================

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  /// Waits 2 seconds and then replaces this screen with LoginScreen.
  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    // Use mounted check before using BuildContext after an async gap
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Blue gradient filling the entire screen
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon — medical cross
              Icon(
                Icons.local_hospital_rounded,
                size: 90,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              // App name
              Text(
                'Doctor Booking',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 10),
              // Tagline
              Text(
                'Your health, our priority',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
