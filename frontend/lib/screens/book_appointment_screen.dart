// ================================================================
//  lib/screens/book_appointment_screen.dart
//  Doctor Appointment Booking App — Book Appointment Screen
// ================================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/doctor_model.dart';
import '../models/appointment_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  static const Color _primary = Color(0xFF1565C0);

  final _formKey               = GlobalKey<FormState>();
  // ── Patient detail controllers ────────────────────────────────
  final _nameController        = TextEditingController();
  final _ageController         = TextEditingController();
  final _symptomsController    = TextEditingController();
  final _medHistController     = TextEditingController();
  final _insuranceController   = TextEditingController();
  final _emergencyController   = TextEditingController();

  // ── Dropdown selections ───────────────────────────────────────
  String? _gender;
  String? _bloodGroup;
  bool    _hasMedicalInsurance = false;

  // ── Appointment schedule ──────────────────────────────────────
  DateTime?      _selectedDate;
  String?        _selectedTime;

  List<dynamic>  _availability    = [];
  bool           _loadingAvail    = true;
  Set<String>    _availableDays   = {};
  List<String>   _availableSlots  = [];

  static const _dayNames  = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _genders   = ['Male', 'Female', 'Other'];
  static const _bloodGroups = ['A+','A-','B+','B-','AB+','AB-','O+','O-','Unknown'];

  @override
  void initState() {
    super.initState();
    // Fetch availability after first frame so we have the route argument
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final doctor =
          ModalRoute.of(context)!.settings.arguments as Doctor;
      _fetchAvailability(doctor.id);
    });
  }

  Future<void> _fetchAvailability(String doctorId) async {
    setState(() => _loadingAvail = true);
    try {
      final res   = await http.get(
        Uri.parse('http://localhost:3000/availability/$doctorId'),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List;
        final days = data
            .map((s) => (s['dayOfWeek'] ?? '').toString())
            .toSet();
        setState(() {
          _availability  = data;
          _availableDays = days;
          _loadingAvail  = false;
        });
      } else {
        setState(() => _loadingAvail = false);
      }
    } catch (_) {
      setState(() => _loadingAvail = false);
    }
  }

  // Returns 'Mon', 'Tue' etc. for a given DateTime
  String _shortDay(DateTime d) => _dayNames[d.weekday - 1];

  // Generates the next N upcoming dates (from today) whose weekday
  // is in _availableDays, up to 28 days ahead — used for the date strip.
  List<DateTime> _upcomingDates() {
    final today = DateTime.now();
    final today0 = DateTime(today.year, today.month, today.day);
    final result = <DateTime>[];
    for (int i = 0; i <= 28; i++) {
      final d = today0.add(Duration(days: i));
      if (_availableDays.contains(_shortDay(d))) {
        result.add(d);
      }
    }
    return result;
  }

  // When user taps a date chip, load that day's time slots
  void _onDatePicked(DateTime date) {
    final dayName = _shortDay(date);
    dynamic schedule;
    for (final s in _availability) {
      if (s['dayOfWeek'] == dayName) {
        schedule = s;
        break;
      }
    }

    final slots = schedule != null
        ? List<String>.from(schedule['availableSlots'] as List? ?? [])
        : <String>[];

    setState(() {
      _selectedDate   = date;
      _selectedTime   = null;
      _availableSlots = slots;
    });
  }

  Future<void> _submitBooking(Doctor doctor) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an appointment date')),
      );
      return;
    }
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }

    final appointment = Appointment(
      doctorId:            doctor.id.length == 24 ? doctor.id : null,
      doctorName:          doctor.name,
      patientName:         _nameController.text.trim(),
      date:                _selectedDate!.toIso8601String(),
      time:                _selectedTime!,
      symptoms:            _symptomsController.text.trim(),
      age:                 int.tryParse(_ageController.text.trim()),
      gender:              _gender,
      bloodGroup:          _bloodGroup,
      medicalHistory:      _medHistController.text.trim().isEmpty
                               ? null
                               : _medHistController.text.trim(),
      hasMedicalInsurance: _hasMedicalInsurance,
      insuranceProvider:   _hasMedicalInsurance &&
                               _insuranceController.text.trim().isNotEmpty
                               ? _insuranceController.text.trim()
                               : null,
      emergencyContact:    _emergencyController.text.trim().isEmpty
                               ? null
                               : _emergencyController.text.trim(),
    );

    try {
      final saved = await ApiService.bookAppointment(appointment);
      if (!mounted) return;
      Navigator.pushNamed(context, '/success', arguments: saved);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _symptomsController.dispose();
    _medHistController.dispose();
    _insuranceController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doctor = ModalRoute.of(context)!.settings.arguments as Doctor;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Doctor summary card ───────────────────────────
              _DoctorSummaryCard(doctor: doctor),
              const SizedBox(height: 16),

              // ── Availability legend ───────────────────────────
              if (!_loadingAvail && _availableDays.isNotEmpty)
                _AvailabilityLegend(availableDays: _availableDays),
              const SizedBox(height: 20),

              // ── Patient details ───────────────────────────────
              const _SectionLabel(label: 'Patient Details'),
              const SizedBox(height: 12),

              // Patient name
              InputField(
                label: 'Patient Full Name *',
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Full name is required';
                  if (v.trim().length < 2) return 'Name must be at least 2 characters';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Age + Gender row
              Row(
                children: [
                  // Age
                  Expanded(
                    flex: 2,
                    child: InputField(
                      label: 'Age *',
                      controller: _ageController,
                      prefixIcon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Age required';
                        final n = int.tryParse(v.trim());
                        if (n == null) return 'Enter a valid number';
                        if (n < 1 || n > 120) return '1–120 only';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Gender
                  Expanded(
                    flex: 3,
                    child: _StyledDropdown<String>(
                      label: 'Gender *',
                      icon: Icons.wc_outlined,
                      value: _gender,
                      items: _genders,
                      itemLabel: (g) => g,
                      onChanged: (v) => setState(() => _gender = v),
                      validator: (v) => v == null ? 'Select gender' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Blood group
              _StyledDropdown<String>(
                label: 'Blood Group *',
                icon: Icons.bloodtype_outlined,
                value: _bloodGroup,
                items: _bloodGroups,
                itemLabel: (b) => b,
                onChanged: (v) => setState(() => _bloodGroup = v),
                validator: (v) => v == null ? 'Select blood group' : null,
              ),
              const SizedBox(height: 14),

              // Medical history
              InputField(
                label: 'Medical History / Known Allergies',
                controller: _medHistController,
                prefixIcon: Icons.medical_information_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 14),

              // Insurance toggle
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 2),
                  secondary: Icon(Icons.health_and_safety_outlined,
                      color: _hasMedicalInsurance
                          ? Colors.green.shade600
                          : Colors.grey),
                  title: const Text('Medical Insurance',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    _hasMedicalInsurance ? 'Covered' : 'Not covered',
                    style: TextStyle(
                      fontSize: 12,
                      color: _hasMedicalInsurance
                          ? Colors.green.shade600
                          : Colors.grey,
                    ),
                  ),
                  value: _hasMedicalInsurance,
                  activeThumbColor: Colors.green.shade600,
                  onChanged: (v) => setState(() {
                    _hasMedicalInsurance = v;
                    if (!v) _insuranceController.clear();
                  }),
                ),
              ),

              // Insurance provider — only shown when toggled on
              if (_hasMedicalInsurance) ...[
                const SizedBox(height: 10),
                InputField(
                  label: 'Insurance Provider *',
                  controller: _insuranceController,
                  prefixIcon: Icons.corporate_fare_outlined,
                  validator: (v) {
                    if (_hasMedicalInsurance &&
                        (v == null || v.trim().isEmpty)) {
                      return 'Enter your insurance provider name';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 14),

              // Emergency contact
              InputField(
                label: 'Emergency Contact (Name & Phone) *',
                controller: _emergencyController,
                prefixIcon: Icons.emergency_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Emergency contact is required';
                  }
                  if (v.trim().length < 5) {
                    return 'Please enter name and phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),

              // ── Appointment schedule ──────────────────────────
              const _SectionLabel(label: 'Appointment Schedule'),
              const SizedBox(height: 12),

              // Date strip — clickable upcoming date chips
              if (_loadingAvail)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_availableDays.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: const Text(
                    'Doctor has not set availability yet.',
                    style: TextStyle(fontSize: 13),
                  ),
                )
              else ...[
                // show up to 4 weeks of available dates as tappable chips
                _DateStrip(
                  dates: _upcomingDates(),
                  selectedDate: _selectedDate,
                  onSelect: _onDatePicked,
                  shortDay: _shortDay,
                ),
                if (_selectedDate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Selected: ${_selectedDate!.day.toString().padLeft(2,'0')}/'
                      '${_selectedDate!.month.toString().padLeft(2,'0')}/'
                      '${_selectedDate!.year} (${_shortDay(_selectedDate!)})',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                // hidden validator for date
                FormField<DateTime>(
                  initialValue: _selectedDate,
                  validator: (_) => _selectedDate == null
                      ? 'Please select an appointment date'
                      : null,
                  builder: (state) => state.hasError
                      ? Padding(
                          padding: const EdgeInsets.only(top: 4, left: 4),
                          child: Text(state.errorText!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        )
                      : const SizedBox.shrink(),
                ),
              ],

              // ── Time slot picker ──────────────────────────────
              if (_selectedDate != null) ...[
                const _SectionLabel(label: 'Select Time Slot'),
                const SizedBox(height: 8),
                _TimeSlotPicker(
                  availableSlots: _availableSlots,
                  selectedTime:   _selectedTime,
                  onSelect: (t) => setState(() => _selectedTime = t),
                ),
                // hidden validator for time
                FormField<String>(
                  initialValue: _selectedTime,
                  validator: (_) => _selectedTime == null
                      ? 'Please select a time slot'
                      : null,
                  builder: (state) => state.hasError
                      ? Padding(
                          padding: const EdgeInsets.only(top: 4, left: 12),
                          child: Text(
                            state.errorText!,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 12),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 22),
              ],

              // ── Symptoms ──────────────────────────────────────
              const _SectionLabel(label: 'Reason for Visit'),
              const SizedBox(height: 12),
              InputField(
                label: 'Symptoms / Reason *',
                controller: _symptomsController,
                prefixIcon: Icons.notes_outlined,
                maxLines: 3,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please describe your symptoms or reason';
                  }
                  if (v.trim().length < 5) {
                    return 'Please provide more detail (min 5 chars)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),

              CustomButton(
                label: 'Confirm Booking',
                onPressed: () => _submitBooking(doctor),
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  DOCTOR SUMMARY CARD
// ════════════════════════════════════════════════════════════════
class _DoctorSummaryCard extends StatelessWidget {
  final Doctor doctor;
  const _DoctorSummaryCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              doctor.name.isNotEmpty ? doctor.name[0].toUpperCase() : 'D',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dr. ${doctor.name}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                Text(doctor.specialization,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13)),
                if (doctor.hospitalAffiliation.isNotEmpty)
                  Text(doctor.hospitalAffiliation,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12)),
              ],
            ),
          ),
          if (doctor.consultationFee > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${doctor.consultationFee.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text('per visit',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11)),
              ],
            ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  AVAILABILITY LEGEND — shows which days doctor is available
// ════════════════════════════════════════════════════════════════
class _AvailabilityLegend extends StatelessWidget {
  final Set<String> availableDays;

  const _AvailabilityLegend({
    required this.availableDays,
  });

  static const _allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    if (availableDays.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.orange.shade700, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Doctor has not set availability yet. You can still book — the doctor will confirm.',
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Doctor\'s Available Days',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Row(
          children: _allDays.map((day) {
            final available = availableDays.contains(day);
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: available
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: available
                        ? Colors.green.shade300
                        : Colors.red.shade200,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      day,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: available
                            ? Colors.green.shade700
                            : Colors.red.shade400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(
                      available
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 12,
                      color: available
                          ? Colors.green.shade600
                          : Colors.red.shade300,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  TIME SLOT PICKER — grid of chips coloured by availability
// ════════════════════════════════════════════════════════════════
class _TimeSlotPicker extends StatelessWidget {
  final List<String> availableSlots;
  final String?      selectedTime;
  final ValueChanged<String> onSelect;

  const _TimeSlotPicker({
    required this.availableSlots,
    required this.selectedTime,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (availableSlots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.block_rounded, color: Colors.red.shade400, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Doctor is not available on this day. Please choose another date.',
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableSlots.map((slot) {
        final isSelected = slot == selectedTime;
        return GestureDetector(
          onTap: () => onSelect(slot),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF1565C0)
                  : Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF1565C0)
                    : Colors.green.shade300,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF1565C0).withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.access_time_rounded,
                  size: 14,
                  color: isSelected ? Colors.white : Colors.green.shade700,
                ),
                const SizedBox(width: 6),
                Text(
                  slot,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.green.shade800,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  DATE STRIP — scrollable row of upcoming available dates
// ════════════════════════════════════════════════════════════════
class _DateStrip extends StatelessWidget {
  final List<DateTime>           dates;
  final DateTime?                selectedDate;
  final ValueChanged<DateTime>   onSelect;
  final String Function(DateTime) shortDay;

  const _DateStrip({
    required this.dates,
    required this.selectedDate,
    required this.onSelect,
    required this.shortDay,
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static const _monthNames = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: const Text(
          'No available dates in the next 4 weeks.',
          style: TextStyle(fontSize: 13),
        ),
      );
    }

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final d = dates[i];
          final selected = selectedDate != null && _isSameDay(d, selectedDate!);
          return GestureDetector(
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 58,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF1565C0)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF1565C0)
                      : Colors.green.shade300,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF1565C0).withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        )
                      ]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    shortDay(d),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected
                          ? Colors.white
                          : Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    d.day.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    _monthNames[d.month],
                    style: TextStyle(
                      fontSize: 11,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  STYLED DROPDOWN — consistent drop-down matching InputField style
// ════════════════════════════════════════════════════════════════
class _StyledDropdown<T> extends StatelessWidget {
  final String            label;
  final IconData          icon;
  final T?                value;
  final List<T>           items;
  final String Function(T) itemLabel;
  final ValueChanged<T?>  onChanged;
  final String? Function(T?)? validator;

  const _StyledDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      items: items
          .map((t) => DropdownMenuItem<T>(
                value: t,
                child: Text(itemLabel(t)),
              ))
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  HELPERS
// ════════════════════════════════════════════════════════════════
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      );
}
