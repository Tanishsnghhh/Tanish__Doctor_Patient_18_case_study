// ================================================================
//  lib/screens/login_screen.dart
//  Doctor Appointment Booking App — Unified Login Screen
// ================================================================
//  Single page with a Patient / Doctor tab toggle at the top.
//  Both tabs share the same form fields; only the API endpoint
//  and post-login route differ.
// ================================================================

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  late final TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {})); // rebuild on tab switch
  }

  bool get _isDoctor => _tabController.index == 1;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final AuthResult result;

      if (_isDoctor) {
        result = await AuthService.doctorLogin(
          email:    _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        result = await AuthService.login(
          email:    _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      await StorageService.saveAuth(
        token: result.token,
        user:  result.user,
        role:  result.role,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),

              // ── Hero image ─────────────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/patient_doc.jpg',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),

              // ── Heading ────────────────────────────────────────
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Login to continue',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // ── Patient / Doctor tab selector ──────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF1565C0),
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(icon: Icon(Icons.person_outline),    text: 'Patient'),
                    Tab(icon: Icon(Icons.medical_services_outlined), text: 'Doctor'),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Login Form ─────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    InputField(
                      label:        'Email Address',
                      controller:   _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon:   Icons.email_outlined,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Please enter your email';
                        if (!v.contains('@')) return 'Enter a valid email address';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    InputField(
                      label:       'Password',
                      controller:  _passwordController,
                      obscureText: true,
                      prefixIcon:  Icons.lock_outline,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter your password';
                        if (v.length < 6) return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    CustomButton(
                      label:  _loading
                          ? (_isDoctor ? 'Logging in as Doctor...' : 'Logging in...')
                          : (_isDoctor ? 'Login as Doctor' : 'Login as Patient'),
                      onPressed: () { if (!_loading) _handleLogin(); },
                      icon: Icons.login,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Register link — adapts to active tab ───────────
              TextButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.pushReplacementNamed(
                        context,
                        _isDoctor ? '/doctor-register' : '/register',
                      ),
                child: Text(
                  _isDoctor
                      ? "New doctor? Register here"
                      : "Don't have an account? Register",
                  style: const TextStyle(color: Color(0xFF1565C0)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
