// ================================================================
//  lib/screens/doctor_list_screen.dart
//  Doctor Appointment Booking App — Doctor List Screen
// ================================================================
//  Fetches all doctors from MongoDB via GET /doctors.
//  Features:
//    • Live search bar (name / specialization)
//    • Horizontal specialization filter chips
//    • Cards showing name, specialization, rating, experience,
//      consultation fee, hospital, and verification status
// ================================================================

import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import '../services/api_service.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  static const Color _primary = Color(0xFF1565C0);

  // All specialization categories (matches Doctor.js enum)
  static const List<String> _categories = [
    'All',
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
    'Orthopedic',
    'Pediatrics',
    'Gynecology',
    'Ophthalmology',
    'Psychiatry',
    'ENT (Ear, Nose & Throat)',
    'Other',
  ];

  List<Doctor> _allDoctors  = [];
  List<Doctor> _filtered    = [];
  bool         _loading     = true;
  String?      _error;
  String       _selectedCat = 'All';
  String       _searchQuery = '';

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() { _loading = true; _error = null; });
    try {
      final docs = await ApiService.fetchDoctors();
      setState(() {
        _allDoctors = docs;
        _loading    = false;
      });
      _applyFilters();
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _allDoctors.where((d) {
        final matchCat = _selectedCat == 'All' ||
            d.specialization == _selectedCat;
        final q = _searchQuery.toLowerCase().trim();
        final matchSearch = q.isEmpty ||
            d.name.toLowerCase().contains(q) ||
            d.specialization.toLowerCase().contains(q) ||
            d.hospitalAffiliation.toLowerCase().contains(q);
        return matchCat && matchSearch;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text('Find a Doctor'),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadDoctors,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Search bar ────────────────────────────────────────
          Container(
            color: _primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) {
                _searchQuery = v;
                _applyFilters();
              },
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search by name, specialization, hospital…',
                hintStyle: const TextStyle(color: Colors.black45),
                prefixIcon: const Icon(Icons.search, color: Colors.black45),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.black45),
                        onPressed: () {
                          _searchController.clear();
                          _searchQuery = '';
                          _applyFilters();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ── Specialization filter chips ───────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: _categories.map((cat) {
                  final selected = _selectedCat == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedCat = cat);
                        _applyFilters();
                      },
                      selectedColor: _primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                      backgroundColor: const Color(0xFFF0F0F0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected ? _primary : Colors.transparent,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ── Result count ──────────────────────────────────────
          if (!_loading && _error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: Text(
                '${_filtered.length} doctor${_filtered.length == 1 ? '' : 's'} found',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          // ── Content area ──────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _ErrorView(error: _error!, onRetry: _loadDoctors)
                    : _filtered.isEmpty
                        ? const _EmptyView()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            itemCount: _filtered.length,
                            itemBuilder: (context, index) =>
                                _DoctorCard(
                                  doctor: _filtered[index],
                                  onView: () => Navigator.pushNamed(
                                    context,
                                    '/doctorDetail',
                                    arguments: _filtered[index],
                                  ),
                                ),
                          ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  DOCTOR CARD
// ════════════════════════════════════════════════════════════════
class _DoctorCard extends StatelessWidget {
  final Doctor        doctor;
  final VoidCallback  onView;

  const _DoctorCard({required this.doctor, required this.onView});

  String _initials(String name) => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final isApproved = doctor.verificationStatus == 'approved';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.12),
                  child: Text(
                    _initials(doctor.name),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name + spec + verification
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Dr. ${doctor.name}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isApproved)
                            const Icon(Icons.verified_rounded,
                                color: Colors.green, size: 16),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.specialization,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF1565C0)),
                      ),
                      if (doctor.hospitalAffiliation.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(children: [
                          const Icon(Icons.local_hospital_outlined,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              doctor.hospitalAffiliation,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ]),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Stats row
            Row(
              children: [
                // Rating
                _StatBadge(
                  icon: Icons.star_rounded,
                  iconColor: Colors.amber,
                  label: doctor.rating.toStringAsFixed(1),
                ),
                const SizedBox(width: 10),
                // Experience
                _StatBadge(
                  icon: Icons.work_outline_rounded,
                  iconColor: Colors.blueGrey,
                  label: '${doctor.experience} yrs',
                ),
                const SizedBox(width: 10),
                // Consultation fee
                if (doctor.consultationFee > 0)
                  _StatBadge(
                    icon: Icons.currency_rupee_rounded,
                    iconColor: Colors.green,
                    label: '₹${doctor.consultationFee.toStringAsFixed(0)}',
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: onView,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    textStyle: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Book'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final Color    iconColor;
  final String   label;

  const _StatBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 3),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      );
}

// ════════════════════════════════════════════════════════════════
//  ERROR / EMPTY STATES
// ════════════════════════════════════════════════════════════════
class _ErrorView extends StatelessWidget {
  final String       error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                'Could not load doctors.\n$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon:  const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No doctors match your search.\nTry a different filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
}

