// ================================================================
//  lib/screens/doctor_detail_screen.dart
//  Doctor Appointment Booking App — Doctor Detail Screen
// ================================================================
//
//  PURPOSE:
//    Displays a comprehensive profile for a single doctor.
//    Receives the Doctor object via ModalRoute arguments (passed
//    from DoctorListScreen when the user taps "View").
//
//  UI STRUCTURE:
//    Scaffold
//    ├─ AppBar (doctor name)
//    └─ SingleChildScrollView
//       └─ Column
//          ├─ _HeaderCard  (avatar, name, spec, rating)
//          ├─ SizedBox
//          ├─ _StatsRow    (experience, rating value, specialization)
//          ├─ SizedBox
//          ├─ _AboutSection (bio text)
//          ├─ SizedBox
//          └─ CustomButton ("Book Appointment" → /book)
//
//  DATA FLOW:
//    Route arguments → Doctor object →
//    passed to BookAppointmentScreen as arguments at /book
//
//  NAVIGATION:
//    "Book Appointment" → pushNamed('/book', arguments: doctor)
// ================================================================

import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_button.dart';

class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  List<Map<String, dynamic>> _reviews = [];
  bool _reviewsLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only fetch once — guard with _reviewsLoading initial state
    if (_reviewsLoading) {
      final doctor =
          ModalRoute.of(context)!.settings.arguments as Doctor;
      _loadReviews(doctor.id);
    }
  }

  Future<void> _loadReviews(String doctorId) async {
    try {
      final reviews = await ApiService.fetchReviews(doctorId);
      if (mounted) setState(() { _reviews = reviews; _reviewsLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _reviewsLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the Doctor passed as a named route argument
    final doctor = ModalRoute.of(context)!.settings.arguments as Doctor;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(title: Text(doctor.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile header card ──────────────────────────────
            _HeaderCard(doctor: doctor),
            const SizedBox(height: 20),

            // ── Stats row (experience / rating / specialty) ──────
            _StatsRow(doctor: doctor),
            const SizedBox(height: 20),

            // ── Consultation fee + hospital ──────────────────────
            if (doctor.hospitalAffiliation.isNotEmpty ||
                doctor.consultationFee > 0)
              _InfoRow(doctor: doctor),
            if (doctor.hospitalAffiliation.isNotEmpty ||
                doctor.consultationFee > 0)
              const SizedBox(height: 20),

            // ── About / bio section ──────────────────────────────
            _AboutSection(doctor: doctor),
            const SizedBox(height: 20),

            // ── Reviews section ──────────────────────────────────
            _ReviewsSection(
              reviews: _reviews,
              loading: _reviewsLoading,
            ),
            const SizedBox(height: 28),

            // ── Book appointment button ──────────────────────────
            CustomButton(
              label: 'Book Appointment',
              onPressed: () => Navigator.pushNamed(
                context,
                '/book',
                arguments: doctor, // pass doctor to BookAppointmentScreen
              ),
              icon: Icons.calendar_month_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Reviews section — average rating + review list
// ──────────────────────────────────────────────────────────────
class _ReviewsSection extends StatelessWidget {
  final List<Map<String, dynamic>> reviews;
  final bool loading;
  const _ReviewsSection({required this.reviews, required this.loading});

  @override
  Widget build(BuildContext context) {
    // Show a subtle loading state while fetching
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    // Compute average
    double avg = 0;
    if (reviews.isNotEmpty) {
      final sum = reviews.fold<num>(
          0, (acc, r) => acc + ((r['rating'] as num?) ?? 0));
      avg = sum / reviews.length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            const Text('Patient Reviews',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (reviews.isNotEmpty) ...[
              const Icon(Icons.star_rounded,
                  color: Colors.amber, size: 18),
              const SizedBox(width: 4),
              Text(avg.toStringAsFixed(1),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(width: 4),
              Text('(${reviews.length})',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13)),
            ],
          ],
        ),
        const SizedBox(height: 10),

        if (reviews.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.rate_review_outlined,
                    color: Colors.grey, size: 20),
                SizedBox(width: 10),
                Text('No reviews yet. Be the first to rate!',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          )
        else
          ...reviews.map((r) => _ReviewCard(review: r)),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Single review card
// ──────────────────────────────────────────────────────────────
class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final rating  = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = (review['comment'] as String?) ?? '';
    // patientId is populated by backend as { name: '...' }
    final patientName = (() {
      final pid = review['patientId'];
      if (pid is Map) return (pid['name'] as String?) ?? 'Patient';
      return 'Patient';
    })();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Star row
              Row(
                children: List.generate(5, (i) => Icon(
                  i < rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: Colors.amber,
                  size: 16,
                )),
              ),
              const Spacer(),
              Text(patientName,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(comment,
                style: const TextStyle(
                    fontSize: 13, color: Colors.black87)),
          ],
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Header card — large avatar, name, specialization, stars
// ──────────────────────────────────────────────────────────────
class _HeaderCard extends StatelessWidget {
  final Doctor doctor;
  const _HeaderCard({required this.doctor});

  /// Build initials from the doctor's full name.
  String get _initials {
    final parts = doctor.name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Large circular avatar with initials
            CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFF1565C0),
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 20),
            // Name + specialization column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. ${doctor.name}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialization,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Star icons
                  Row(
                    children: List.generate(5, (i) {
                      if (i < doctor.rating.floor()) {
                        return const Icon(Icons.star, size: 16,
                            color: Colors.amber);
                      } else if (i < doctor.rating) {
                        return const Icon(Icons.star_half, size: 16,
                            color: Colors.amber);
                      }
                      return const Icon(Icons.star_border, size: 16,
                          color: Colors.amber);
                    }),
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

// ──────────────────────────────────────────────────────────────
//  Stats row — three equal-width info tiles
// ──────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final Doctor doctor;
  const _StatsRow({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Experience tile
        Expanded(
          child: _StatTile(
            icon: Icons.work_outline,
            label: 'Experience',
            value: '${doctor.experience} yrs',
          ),
        ),
        const SizedBox(width: 12),
        // Rating tile
        Expanded(
          child: _StatTile(
            icon: Icons.star_outline,
            label: 'Rating',
            value: doctor.rating.toStringAsFixed(1),
          ),
        ),
        const SizedBox(width: 12),
        // Specialty tile
        Expanded(
          child: _StatTile(
            icon: Icons.local_hospital_outlined,
            label: 'Specialty',
            value: doctor.specialization.split(' ').first, // first word
          ),
        ),
      ],
    );
  }
}

/// Single statistic tile used inside _StatsRow.
class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF1565C0), size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Info row — consultation fee + hospital
// ──────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final Doctor doctor;
  const _InfoRow({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (doctor.consultationFee > 0)
          Expanded(
            child: _StatTile(
              icon: Icons.currency_rupee_rounded,
              label: 'Consultation Fee',
              value: '₹${doctor.consultationFee.toStringAsFixed(0)}',
            ),
          ),
        if (doctor.consultationFee > 0 && doctor.hospitalAffiliation.isNotEmpty)
          const SizedBox(width: 12),
        if (doctor.hospitalAffiliation.isNotEmpty)
          Expanded(
            child: _StatTile(
              icon: Icons.local_hospital_outlined,
              label: 'Hospital',
              value: doctor.hospitalAffiliation,
            ),
          ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  About section — real bio from MongoDB
// ──────────────────────────────────────────────────────────────
class _AboutSection extends StatelessWidget {
  final Doctor doctor;
  const _AboutSection({required this.doctor});

  @override
  Widget build(BuildContext context) {
    // Use real bio from MongoDB; fall back to generated text if empty
    final bio = doctor.bio.isNotEmpty
        ? doctor.bio
        : 'Dr. ${doctor.name} is a highly experienced '
            '${doctor.specialization} specialist with '
            '${doctor.experience} years of clinical practice. '
            'Known for patient-centred care and evidence-based treatment, '
            'Dr. ${doctor.name.split(' ').first} holds a top patient '
            'satisfaction rating of ${doctor.rating.toStringAsFixed(1)}/5.0.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          bio,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            height: 1.6, // line-height for readability
          ),
        ),
      ],
    );
  }
}
