// ================================================================
//  lib/main.dart
//  Doctor Appointment Booking App — Application Entry Point
// ================================================================
//
//  PURPOSE:
//    Bootstraps the Flutter application, configures the Material 3
//    blue/teal healthcare theme, and registers all named routes so
//    any screen can navigate using Navigator.pushNamed().
//
//  NAMED ROUTES:
//    /              → SplashScreen
//    /login         → LoginScreen
//    /home          → HomeScreen
//    /doctors       → DoctorListScreen
//    /doctorDetail  → DoctorDetailScreen  (requires Doctor argument)
//    /book          → BookAppointmentScreen (requires Doctor argument)
//    /success       → AppointmentSuccessScreen (requires Appointment argument)
//    /history       → AppointmentHistoryScreen
// ================================================================

import 'package:flutter/material.dart';

// ── Screen imports ───────────────────────────────────────────────
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/doctor_register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/doctor_list_screen.dart';
import 'screens/doctor_detail_screen.dart';
import 'screens/book_appointment_screen.dart';
import 'screens/appointment_success_screen.dart';
import 'screens/appointment_history_screen.dart';

/// Application entry point.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DoctorApp());
}

/// Root widget — configures theme and navigation.
class DoctorApp extends StatelessWidget {
  const DoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ── App metadata ──────────────────────────────────────────
      title: 'Doctor Appointment Booking',
      debugShowCheckedModeBanner: false,

      // ── Material 3 Theme ──────────────────────────────────────
      // Primary: Blue  |  Secondary/Accent: Teal  |  BG: Light grey
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor:   Colors.blue,
          secondary:   Colors.teal,
          surface:     const Color(0xFFF2F4F8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF2F4F8),
        // Consistent card styling across the app
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        // Consistent AppBar styling
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        // Consistent ElevatedButton styling
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        // Consistent input field styling
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 14),
        ),
      ),

      // ── Named routes ──────────────────────────────────────────
      initialRoute: '/',
      routes: {
        '/':             (ctx) => const SplashScreen(),
        '/login':        (ctx) => const LoginScreen(),
        '/register':     (ctx) => const RegisterScreen(),
        '/doctor-register': (ctx) => const DoctorRegisterScreen(),
        '/home':         (ctx) => const HomeScreen(),
        '/doctors':      (ctx) => const DoctorListScreen(),
        '/doctorDetail': (ctx) => const DoctorDetailScreen(),
        '/book':         (ctx) => const BookAppointmentScreen(),
        '/success':      (ctx) => const AppointmentSuccessScreen(),
        '/history':      (ctx) => const AppointmentHistoryScreen(),
      },
    );
  }
}
