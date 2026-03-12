// ================================================================
//  lib/screens/doctor_register_screen.dart
//  Doctor Appointment Booking App — Doctor Registration Screen
// ================================================================
//  Full production doctor registration covering:
//  fullName, email, password, phone, gender, medicalLicenseNumber,
//  specialization (dropdown), experienceYears, hospitalAffiliation,
//  consultationFee, bio, languagesSpoken.
// ================================================================

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';

class DoctorRegisterScreen extends StatefulWidget {
  const DoctorRegisterScreen({super.key});

  @override
  State<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

class _DoctorRegisterScreenState extends State<DoctorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ───────────────────────────────────────────────
  final _fullNameController         = TextEditingController();
  final _emailController            = TextEditingController();
  final _passwordController         = TextEditingController();
  final _phoneController            = TextEditingController();
  final _licenseController          = TextEditingController();
  final _experienceController       = TextEditingController();
  final _hospitalController         = TextEditingController();
  final _consultationFeeController  = TextEditingController();
  final _bioController              = TextEditingController();
  final _languagesController        = TextEditingController(); // comma-separated

  // ── Dropdown state ────────────────────────────────────────────
  String? _selectedGender;
  String? _selectedSpecialization;

  bool _loading = false;

  static const List<String> _genders = ['Male', 'Female', 'Other'];

  static const List<String> _specializations = [
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
    'Orthopedic',
    'Pediatrics',
    'Psychiatry',
    'Gynecology',
    'Ophthalmology',
    'ENT (Ear, Nose & Throat)',
    'Other',
  ];

  // ── Submit ────────────────────────────────────────────────────
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final languages = _languagesController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final result = await AuthService.doctorRegister(
        fullName:            _fullNameController.text.trim(),
        email:               _emailController.text.trim(),
        password:            _passwordController.text,
        phoneNumber:         _phoneController.text.trim(),
        gender:              _selectedGender ?? '',
        medicalLicenseNumber: _licenseController.text.trim(),
        specialization:      _selectedSpecialization ?? '',
        experienceYears:     int.tryParse(_experienceController.text) ?? 0,
        hospitalAffiliation: _hospitalController.text.trim(),
        consultationFee:     double.tryParse(_consultationFeeController.text) ?? 0,
        bio:                 _bioController.text.trim(),
        languagesSpoken:     languages,
      );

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
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    _hospitalController.dispose();
    _consultationFeeController.dispose();
    _bioController.dispose();
    _languagesController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _sectionHeading(String title, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF1B5E20)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
      );

  InputDecoration _dropdownDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText:   label,
        prefixIcon:  Icon(icon),
        filled:      true,
        fillColor:   Colors.white,
        border:      OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:   const BorderSide(color: Color(0xFFCFD8DC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:   const BorderSide(color: Color(0xFF1B5E20), width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: const Text('Doctor Registration'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Hero image ──────────────────────────────────
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/patient_doc.jpg',
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),

                // Page heading
                const Text(
                  'Doctor Registration',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Register your professional profile',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // ════════════════════════════════════════════════
                //  SECTION 1 — Account
                // ════════════════════════════════════════════════
                _sectionHeading('Account Details', Icons.manage_accounts_outlined),

                InputField(
                  label: 'Full Name',
                  controller: _fullNameController,
                  prefixIcon: Icons.person_outline,
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'Please enter your full name';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                InputField(
                  label: 'Email Address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'Please enter your email';
                    if (!(v ?? '').contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                InputField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (v) {
                    if ((v ?? '').isEmpty) return 'Please enter a password';
                    if ((v ?? '').length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // ════════════════════════════════════════════════
                //  SECTION 2 — Personal Info
                // ════════════════════════════════════════════════
                _sectionHeading('Personal Information', Icons.badge_outlined),

                InputField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'Please enter your phone number';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: _dropdownDecoration('Gender', Icons.wc_outlined),
                  items: _genders
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedGender = v),
                ),
                const SizedBox(height: 24),

                // ════════════════════════════════════════════════
                //  SECTION 3 — Professional Details
                // ════════════════════════════════════════════════
                _sectionHeading('Professional Details', Icons.medical_services_outlined),

                InputField(
                  label: 'Medical License Number',
                  controller: _licenseController,
                  prefixIcon: Icons.verified_outlined,
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'License number is required';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _selectedSpecialization,
                  decoration: _dropdownDecoration(
                      'Specialization', Icons.local_hospital_outlined),
                  items: _specializations
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedSpecialization = v),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Please select a specialization' : null,
                ),
                const SizedBox(height: 14),

                Row(children: [
                  Expanded(
                    child: InputField(
                      label: 'Experience (years)',
                      controller: _experienceController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.work_history_outlined,
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return 'Required';
                        if (int.tryParse(v ?? '') == null) return 'Must be a number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InputField(
                      label: 'Consultation Fee (₹)',
                      controller: _consultationFeeController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.currency_rupee_outlined,
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return 'Required';
                        if (double.tryParse(v ?? '') == null) return 'Invalid fee';
                        return null;
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 14),

                InputField(
                  label: 'Hospital / Clinic Affiliation',
                  controller: _hospitalController,
                  prefixIcon: Icons.local_hospital_outlined,
                ),
                const SizedBox(height: 14),

                InputField(
                  label: 'Languages Spoken  (comma-separated)',
                  controller: _languagesController,
                  prefixIcon: Icons.translate_outlined,
                ),
                const SizedBox(height: 24),

                // ════════════════════════════════════════════════
                //  SECTION 4 — Bio
                // ════════════════════════════════════════════════
                _sectionHeading('About You', Icons.info_outline),

                InputField(
                  label: 'Short Bio',
                  controller: _bioController,
                  prefixIcon: Icons.description_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 30),

                // ── Submit button ──────────────────────────────
                CustomButton(
                  label: _loading ? 'Registering…' : 'Register as Doctor',
                  onPressed: () { if (!_loading) _handleRegister(); },
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text('Already have an account? Login'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
