// ================================================================
//  lib/screens/register_screen.dart
//  Doctor Appointment Booking App — Patient Registration Screen
// ================================================================
//  Extended patient registration with all profile fields:
//  name, email, password, phone, gender, DOB, blood group,
//  address, emergency contact, medical history, allergies.
// ================================================================

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ───────────────────────────────────────────────
  final _nameController           = TextEditingController();
  final _emailController          = TextEditingController();
  final _passwordController       = TextEditingController();
  final _phoneController          = TextEditingController();
  final _cityController           = TextEditingController();
  final _stateController          = TextEditingController();
  final _countryController        = TextEditingController(text: 'India');
  final _pincodeController        = TextEditingController();
  final _emergencyNameController  = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _medicalHistoryController = TextEditingController();
  final _allergiesController      = TextEditingController();

  // ── Dropdown / Date state ─────────────────────────────────────
  String?   _selectedGender;
  String?   _selectedBloodGroup;
  DateTime? _dateOfBirth;

  bool _loading = false;

  static const List<String> _genders     = ['Male', 'Female', 'Other'];
  static const List<String> _bloodGroups = ['A+','A-','B+','B-','AB+','AB-','O+','O-'];

  // ── Date of birth picker ──────────────────────────────────────
  Future<void> _pickDOB() async {
    final now    = DateTime.now();
    final picked = await showDatePicker(
      context:     context,
      initialDate: DateTime(now.year - 25),
      firstDate:   DateTime(1930),
      lastDate:    now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  // ── Submit ────────────────────────────────────────────────────
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final allergies = _allergiesController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final result = await AuthService.register(
        name:                  _nameController.text.trim(),
        email:                 _emailController.text.trim(),
        password:              _passwordController.text,
        phoneNumber:           _phoneController.text.trim(),
        gender:                _selectedGender ?? '',
        dateOfBirth:           _dateOfBirth?.toIso8601String() ?? '',
        bloodGroup:            _selectedBloodGroup ?? '',
        city:                  _cityController.text.trim(),
        state:                 _stateController.text.trim(),
        country:               _countryController.text.trim().isEmpty
                                   ? 'India'
                                   : _countryController.text.trim(),
        pincode:               _pincodeController.text.trim(),
        emergencyContactName:  _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim(),
        medicalHistory:        _medicalHistoryController.text.trim(),
        allergies:             allergies,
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _medicalHistoryController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  // ── Section heading helper ────────────────────────────────────
  Widget _sectionHeading(String title, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF1565C0)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),
          ],
        ),
      );

  // ── Common input decoration ───────────────────────────────────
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
          borderSide:   const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(title: const Text('Patient Registration')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Hero image ─────────────────────────────────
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
                  'Create Patient Account',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1565C0),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fill in your details to get started',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // ══════════════════════════════════════════════
                //  SECTION 1 — Account
                // ══════════════════════════════════════════════
                _sectionHeading('Account Details', Icons.manage_accounts_outlined),

                InputField(
                  label: 'Full Name',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'Please enter your name';
                    if ((v ?? '').trim().length < 2) return 'Name is too short';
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

                // ══════════════════════════════════════════════
                //  SECTION 2 — Personal Info
                // ══════════════════════════════════════════════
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

                // Gender dropdown
                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: _dropdownDecoration('Gender', Icons.wc_outlined),
                  items: _genders
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedGender = v),
                ),
                const SizedBox(height: 14),

                // Date of Birth — tappable field
                GestureDetector(
                  onTap: _pickDOB,
                  child: AbsorbPointer(
                    child: TextFormField(
                      readOnly: true,
                      decoration: _dropdownDecoration(
                        'Date of Birth',
                        Icons.cake_outlined,
                      ).copyWith(
                        hintText: 'Tap to select',
                        suffixIcon: _dateOfBirth != null
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : const Icon(Icons.calendar_today_outlined),
                      ),
                      controller: TextEditingController(
                        text: _dateOfBirth == null
                            ? ''
                            : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
                              '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
                              '${_dateOfBirth!.year}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Blood group dropdown
                DropdownButtonFormField<String>(
                  initialValue: _selectedBloodGroup,
                  decoration: _dropdownDecoration('Blood Group', Icons.bloodtype_outlined),
                  items: _bloodGroups
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedBloodGroup = v),
                ),
                const SizedBox(height: 24),

                // ══════════════════════════════════════════════
                //  SECTION 3 — Address
                // ══════════════════════════════════════════════
                _sectionHeading('Address', Icons.location_on_outlined),

                Row(children: [
                  Expanded(
                    child: InputField(
                      label: 'City',
                      controller: _cityController,
                      prefixIcon: Icons.location_city_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InputField(
                      label: 'State',
                      controller: _stateController,
                      prefixIcon: Icons.map_outlined,
                    ),
                  ),
                ]),
                const SizedBox(height: 14),

                Row(children: [
                  Expanded(
                    child: InputField(
                      label: 'Country',
                      controller: _countryController,
                      prefixIcon: Icons.flag_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InputField(
                      label: 'Pincode',
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.pin_outlined,
                    ),
                  ),
                ]),
                const SizedBox(height: 24),

                // ══════════════════════════════════════════════
                //  SECTION 4 — Emergency Contact
                // ══════════════════════════════════════════════
                _sectionHeading('Emergency Contact', Icons.emergency_outlined),

                InputField(
                  label: 'Contact Name',
                  controller: _emergencyNameController,
                  prefixIcon: Icons.person_pin_outlined,
                ),
                const SizedBox(height: 14),

                InputField(
                  label: 'Contact Phone',
                  controller: _emergencyPhoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_in_talk_outlined,
                ),
                const SizedBox(height: 24),

                // ══════════════════════════════════════════════
                //  SECTION 5 — Medical Info
                // ══════════════════════════════════════════════
                _sectionHeading('Medical Information', Icons.medical_information_outlined),

                InputField(
                  label: 'Medical History',
                  controller: _medicalHistoryController,
                  prefixIcon: Icons.history_edu_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),

                InputField(
                  label: 'Allergies  (e.g. Penicillin, Peanuts)',
                  controller: _allergiesController,
                  prefixIcon: Icons.warning_amber_outlined,
                ),
                const SizedBox(height: 30),

                // ── Submit button ──────────────────────────────
                CustomButton(
                  label: _loading ? 'Creating Account…' : 'Create Account',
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

