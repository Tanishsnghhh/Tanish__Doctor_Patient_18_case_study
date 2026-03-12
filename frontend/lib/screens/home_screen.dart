// ================================================================
//  lib/screens/home_screen.dart
//  Doctor Appointment Booking App — Home / Dashboard Screen
// ================================================================
//
//  PURPOSE:
//    Main landing screen after login.  Acts as a navigation hub
//    with two prominent action cards:
//      1. "Find a Doctor" → DoctorListScreen
//      2. "My Appointments" → AppointmentHistoryScreen
//
//  UI STRUCTURE:
//    Scaffold
//    ├─ AppBar ("Doctor Booking", logout icon)
//    └─ SingleChildScrollView
//       └─ Padding
//          └─ Column
//             ├─ SizedBox
//             ├─ Text     ("Hello,")
//             ├─ Text     ("Find Your Doctor")
//             ├─ SizedBox
//             ├─ _NavCard ("Find a Doctor" → /doctors)
//             ├─ SizedBox
//             └─ _NavCard ("My Appointments" → /history)
//
//  NAVIGATION:
//    Find a Doctor  → pushNamed('/doctors')
//    My Appointments → pushNamed('/history')
//    Logout (AppBar) → pushReplacementNamed('/login')
// ================================================================

import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'doctor_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _role = 'patient';
  String _name = '';
  bool   _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await StorageService.getRole();
    final user = await StorageService.getUser();
    if (!mounted) return;
    setState(() {
      _role   = role;
      _name   = (user?['fullName'] ?? user?['name'] ?? '').toString();
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading spinner until we know the role
    if (!_loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Route doctors to their own dashboard
    if (_role == 'doctor') {
      return const DoctorHomeScreen();
    }

    // ── Patient dashboard ──────────────────────────────────────
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text('Doctor Booking'),
        actions: [
          IconButton(
            icon:    const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              final navigator = Navigator.of(context);
              await StorageService.clearAuth();
              navigator.pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── Greeting ────────────────────────────────────
            Text(
              _name.isNotEmpty ? 'Hello, $_name 👋' : 'Hello, 👋',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            const Text(
              'Find Your Doctor',
              style: TextStyle(
                fontSize:   26,
                fontWeight: FontWeight.bold,
                color:      Color(0xFF1565C0),
              ),
            ),
            const SizedBox(height: 32),

            _NavCard(
              icon:     Icons.search_rounded,
              title:    'Find a Doctor',
              subtitle: 'Browse specialists and book a slot',
              color:    const Color(0xFF1565C0),
              onTap:    () => Navigator.pushNamed(context, '/doctors'),
            ),
            const SizedBox(height: 20),

            _NavCard(
              icon: Icons.calendar_today_rounded,
              title: 'My Appointments',
              subtitle: 'View your upcoming & past bookings',
              color: const Color(0xFF00897B), // teal accent
              onTap: () => Navigator.pushNamed(context, '/history'),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Private helper widget — large tappable navigation card
// ──────────────────────────────────────────────────────────────
class _NavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap, // ripple effect on tap
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          // Left-side colour accent bar implemented with a left border
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: color, width: 6),
            ),
          ),
          child: Row(
            children: [
              // Circular icon container
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 18),
              // Text column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              // Forward arrow
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
