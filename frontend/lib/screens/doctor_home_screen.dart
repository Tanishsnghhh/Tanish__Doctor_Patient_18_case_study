// ================================================================
//  lib/screens/doctor_home_screen.dart
//  Doctor Appointment Booking App — Doctor Dashboard Screen
// ================================================================
//  Full doctor-facing dashboard showing:
//    - Profile summary card (name, specialization, rating, status)
//    - Today's availability slots
//    - Upcoming appointments
//    - Quick action tiles (Set Schedule, Video Call, Reviews, Profile)
// ================================================================

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/api_service.dart';
import '../services/storage_service.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  Map<String, dynamic>? _doctor;
  List<dynamic>  _appointments   = [];
  List<dynamic>  _availability   = [];
  List<dynamic>  _reviews        = [];
  bool           _loadingAppts   = true;
  bool           _loadingAvail   = true;
  bool           _loadingReviews = true;

  // ── Colour palette (green medical theme for doctors) ──────────
  static const Color _primary   = Color(0xFF2E7D32);
  static const Color _bgColor   = Color(0xFFF1F8E9);

  static Uri _endpoint(String path) {
    const base = 'http://localhost:3000';
    return Uri.parse('$base$path');
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final token  = await StorageService.getToken();
    final doctor = await StorageService.getUser();
    if (!mounted) return;
    setState(() => _doctor = doctor);

    await Future.wait([
      _fetchAppointments(token),
      _fetchAvailability(doctor?['_id'] as String?, token),
      _fetchReviews(doctor?['_id'] as String?),
    ]);
  }

  Future<void> _fetchAppointments(String? token) async {
    if (token == null) { setState(() => _loadingAppts = false); return; }
    try {
      final res = await http.get(
        _endpoint('/appointments'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (mounted) setState(() { _appointments = data as List; _loadingAppts = false; });
      } else {
        if (mounted) setState(() => _loadingAppts = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingAppts = false);
    }
  }

  Future<void> _fetchAvailability(String? doctorId, String? token) async {
    if (doctorId == null || token == null) {
      setState(() => _loadingAvail = false);
      return;
    }
    try {
      final res = await http.get(
        _endpoint('/availability/$doctorId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (mounted) setState(() { _availability = data as List; _loadingAvail = false; });
      } else {
        if (mounted) setState(() => _loadingAvail = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingAvail = false);
    }
  }

  Future<void> _fetchReviews(String? doctorId) async {
    if (doctorId == null) {
      if (mounted) setState(() => _loadingReviews = false);
      return;
    }
    try {
      final reviews = await ApiService.fetchReviews(doctorId);
      if (mounted) setState(() { _reviews = reviews; _loadingReviews = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  Future<void> _logout() async {
    await StorageService.clearAuth();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  // ── Helpers ───────────────────────────────────────────────────
  String get _doctorName => (_doctor?['fullName'] ?? _doctor?['name'] ?? 'Doctor').toString();
  String get _specialization => (_doctor?['specialization'] ?? '—').toString();

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () {
              setState(() {
                _loadingAppts = true;
                _loadingAvail = true;
              });
              _loadAll();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: _primary,
        onRefresh: () async => _loadAll(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ══════════════════════════════════════════════════
              //  PROFILE CARD
              // ══════════════════════════════════════════════════
              _ProfileCard(
                name:           _doctorName,
                specialization: _specialization,
                primary:        _primary,
              ),
              const SizedBox(height: 20),

              // ══════════════════════════════════════════════════
              //  STATS OVERVIEW
              // ══════════════════════════════════════════════════
              const _SectionTitle(title: 'My Overview', icon: Icons.bar_chart_outlined),
              const SizedBox(height: 12),
              _StatsOverview(
                doctor:       _doctor,
                appointments: _appointments,
                reviews:      _reviews,
                loading:      _loadingAppts,
                primary:      _primary,
              ),
              const SizedBox(height: 24),

              // ══════════════════════════════════════════════════
              //  AVAILABILITY / SCHEDULE
              // ══════════════════════════════════════════════════
              const _SectionTitle(
                  title: 'My Weekly Schedule', icon: Icons.schedule_outlined),
              const SizedBox(height: 12),
              _loadingAvail
                  ? const _LoadingCard()
                  : _availability.isEmpty
                      ? _EmptyCard(
                          message: 'No schedule set yet.',
                          actionLabel: 'Set Availability',
                          onAction: () => _showSetAvailabilitySheet(context),
                          primary: _primary,
                        )
                      : _AvailabilityList(
                          slots: _availability,
                          primary: _primary,
                          onEdit: () => _showSetAvailabilitySheet(context),
                        ),
              const SizedBox(height: 24),

              // ══════════════════════════════════════════════════
              //  UPCOMING APPOINTMENTS
              // ══════════════════════════════════════════════════
              const _SectionTitle(
                  title: 'Upcoming Appointments',
                  icon: Icons.calendar_month_outlined),
              const SizedBox(height: 12),
              _loadingAppts
                  ? const _LoadingCard()
                  : _appointments.isEmpty
                      ? const _EmptyInfoCard(
                          message: 'No appointments booked yet.')
                      : _AppointmentList(
                          appointments: _appointments,
                          primary: _primary,
                          onReloaded: _loadAll,
                        ),
              const SizedBox(height: 24),

              // ══════════════════════════════════════════════════
              //  COMPLETED APPOINTMENTS
              // ══════════════════════════════════════════════════
              const _SectionTitle(
                  title: 'Completed Appointments',
                  icon: Icons.check_circle_outline),
              const SizedBox(height: 12),
              _loadingAppts || _loadingReviews
                  ? const _LoadingCard()
                  : _CompletedAppointmentList(
                      appointments: _appointments,
                      reviews: _reviews,
                      primary: _primary,
                    ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Set Availability Bottom Sheet ─────────────────────────────
  void _showSetAvailabilitySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SetAvailabilitySheet(
        primary: _primary,
        onSaved: () async {
          Navigator.pop(context);
          final token    = await StorageService.getToken();
          final doctorId = _doctor?['_id'] as String?;
          setState(() => _loadingAvail = true);
          _fetchAvailability(doctorId, token);
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  PROFILE CARD
// ════════════════════════════════════════════════════════════════
class _ProfileCard extends StatelessWidget {
  final String name;
  final String specialization;
  final Color  primary;

  const _ProfileCard({
    required this.name,
    required this.specialization,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:       primary.withValues(alpha: 0.35),
            blurRadius:  12,
            offset:      const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 34,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'D',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Name + specialization
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr. $name',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialization,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  SECTION TITLE
// ════════════════════════════════════════════════════════════════
class _SectionTitle extends StatelessWidget {
  final String   title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize:   17,
            fontWeight: FontWeight.bold,
            color:      Color(0xFF1B5E20),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  STATS OVERVIEW  — live data from MongoDB
// ════════════════════════════════════════════════════════════════
class _StatsOverview extends StatelessWidget {
  final Map<String, dynamic>? doctor;
  final List<dynamic>         appointments;
  final List<dynamic>         reviews;
  final bool                  loading;
  final Color                 primary;

  const _StatsOverview({
    required this.doctor,
    required this.appointments,
    required this.reviews,
    required this.loading,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    // ── Derive stats from live DB data ──────────────────────────
    final fee        = (doctor?['consultationFee'] as num?)?.toInt() ?? 0;
    final experience = (doctor?['experienceYears'] as num?)?.toInt() ?? 0;
    final hospital  = (doctor?['hospitalAffiliation'] as String?) ?? '—';
    final languages = (doctor?['languagesSpoken'] as List?)
                          ?.join(', ') ?? 'English';

    // Reviews count — use the live list fetched from /reviews/:doctorId
    final totalReviews = reviews.length;
    // Avg rating — compute from live reviews list so it's always current
    final liveRating = totalReviews == 0
        ? 0.0
        : reviews.fold<double>(
              0.0,
              (sum, r) => sum + (double.tryParse(r['rating'].toString()) ?? 0.0),
            ) /
            totalReviews;

    // Today's appointment count — all statuses count (pending/confirmed/completed)
    final today    = DateTime.now();
    final todayCount = loading ? 0 : appointments.where((a) {
      final raw = (a['date'] as String? ?? '');
      // Handle both "2026-03-12" and "2026-03-12T00:00:00.000Z"
      final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
      final apptDate = DateTime.tryParse(datePart);
      return apptDate != null &&
          apptDate.year  == today.year &&
          apptDate.month == today.month &&
          apptDate.day   == today.day;
    }).length;

    // Total unique patients
    final totalCount = loading ? 0 : appointments.length;

    return Column(
      children: [
        // ── Row 1: 4 stat cards ────────────────────────────────
        Row(
          children: [
            Expanded(child: _StatCard(
              icon:  Icons.calendar_today_outlined,
              value: loading ? '…' : '$todayCount',
              label: "Today's Appts",
              color: primary,
            )),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(
              icon:  Icons.people_outline,
              value: loading ? '…' : '$totalCount',
              label: 'Total Patients',
              color: Colors.teal.shade700,
            )),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(
              icon:  Icons.star_rounded,
              value: liveRating.toStringAsFixed(1),
              label: 'Avg Rating',
              color: Colors.amber.shade700,
            )),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(
              icon:  Icons.rate_review_outlined,
              value: '$totalReviews',
              label: 'Reviews',
              color: Colors.indigo.shade400,
            )),
          ],
        ),
        const SizedBox(height: 12),

        // ── Row 2: profile info card ───────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset:     const Offset(0, 3),
              ),
            ],
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _InfoChip(Icons.currency_rupee_rounded,
                  '₹$fee / visit', 'Consultation Fee', primary),
              _InfoChip(Icons.work_history_outlined,
                  '$experience yrs', 'Experience', Colors.teal.shade700),
              _InfoChip(Icons.local_hospital_outlined,
                  hospital, 'Hospital', Colors.red.shade400),
              _InfoChip(Icons.translate_outlined,
                  languages, 'Languages', Colors.indigo.shade400),
            ],
          ),
        ),
      ],
    );
  }
}

/// Single square stat card.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String   value;
  final String   label;
  final Color    color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset:     const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding:    const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}

/// Inline info chip used in the profile row.
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   value;
  final String   label;
  final Color    color;

  const _InfoChip(this.icon, this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  AVAILABILITY LIST
// ════════════════════════════════════════════════════════════════
class _AvailabilityList extends StatelessWidget {
  final List<dynamic> slots;
  final Color         primary;
  final VoidCallback  onEdit;

  const _AvailabilityList({
    required this.slots,
    required this.primary,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    const dayOrder = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final sorted   = List<dynamic>.from(slots)
      ..sort((a, b) {
        final ai = dayOrder.indexOf((a['dayOfWeek'] ?? '').toString());
        final bi = dayOrder.indexOf((b['dayOfWeek'] ?? '').toString());
        return ai.compareTo(bi);
      });

    return Column(
      children: [
        ...sorted.map((slot) => _AvailabilityTile(slot: slot, primary: primary)),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onEdit,
            icon:  Icon(Icons.edit_outlined, size: 16, color: primary),
            label: Text('Edit Schedule', style: TextStyle(color: primary)),
          ),
        ),
      ],
    );
  }
}

class _AvailabilityTile extends StatelessWidget {
  final dynamic slot;
  final Color   primary;

  const _AvailabilityTile({required this.slot, required this.primary});

  @override
  Widget build(BuildContext context) {
    final day      = (slot['dayOfWeek']   ?? '—').toString();
    final start    = (slot['startTime']   ?? '—').toString();
    final end      = (slot['endTime']     ?? '—').toString();
    final duration = (slot['slotDuration']?? 30).toString();
    final slots    = slot['availableSlots'] as List? ?? [];

    return Container(
      margin:  const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width:  48,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color:        primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color:      primary,
                      fontSize:   13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.access_time_outlined,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '$start  –  $end',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:        Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${duration}min slots',
                  style: TextStyle(
                    fontSize: 11,
                    color:    Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          if (slots.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: slots
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color:        primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                          border:       Border.all(
                              color: primary.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          s.toString(),
                          style: TextStyle(
                              fontSize: 11, color: primary),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  APPOINTMENTS LIST
// ════════════════════════════════════════════════════════════════
class _AppointmentList extends StatelessWidget {
  final List<dynamic> appointments;
  final Color         primary;
  final VoidCallback  onReloaded;

  const _AppointmentList(
      {required this.appointments, required this.primary, required this.onReloaded});

  @override
  Widget build(BuildContext context) {
    final upcoming = appointments
        .where((a) =>
            (a['status'] ?? '') != 'cancelled' &&
            (a['status'] ?? '') != 'completed')
        .toList();

    if (upcoming.isEmpty) {
      return const _EmptyInfoCard(message: 'No upcoming appointments.');
    }

    return Column(
      children: upcoming
          .take(5)
          .map((a) => _AppointmentTile(appt: a, primary: primary, onCompleted: onReloaded))
          .toList(),
    );
  }
}

class _AppointmentTile extends StatefulWidget {
  final dynamic appt;
  final Color   primary;
  final VoidCallback onCompleted;

  const _AppointmentTile({
    required this.appt,
    required this.primary,
    required this.onCompleted,
  });

  @override
  State<_AppointmentTile> createState() => _AppointmentTileState();
}

class _AppointmentTileState extends State<_AppointmentTile> {
  bool _completing = false;

  Color _statusColor(String s) {
    switch (s) {
      case 'confirmed':  return Colors.green;
      case 'cancelled':  return Colors.red;
      case 'completed':  return Colors.grey;
      default:           return Colors.orange;
    }
  }

  Future<void> _markComplete() async {
    final id = widget.appt['_id']?.toString();
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Mark as Completed?'),
        content: Text(
          'Mark appointment with ${widget.appt['patientName']} as completed?\n\nThe patient will be able to rate you after this.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.green.shade700),
            child: const Text('Yes, Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _completing = true);
    try {
      await ApiService.markAppointmentComplete(id);
      widget.onCompleted();
    } catch (e) {
      if (mounted) {
        setState(() => _completing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')),
              backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appt        = widget.appt;
    final patientName = (appt['patientName'] ?? 'Patient').toString();
    final date        = (appt['date']        ?? '—').toString();
    final time        = (appt['time']        ?? '—').toString();
    final symptoms    = (appt['symptoms']    ?? '—').toString();
    final status      = (appt['status']      ?? 'pending').toString();

    return Container(
      margin:  const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: widget.primary, width: 4)),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius:          22,
                backgroundColor: widget.primary.withValues(alpha: 0.12),
                child: Text(
                  patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.primary, fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patientName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(date,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 10),
                      const Icon(Icons.access_time_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(time,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                      'Symptoms: $symptoms',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:        _statusColor(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status[0].toUpperCase() + status.substring(1),
                  style: TextStyle(
                      fontSize:   10,
                      fontWeight: FontWeight.bold,
                      color:      _statusColor(status)),
                ),
              ),
            ],
          ),
          // ── Mark Complete button ──────────────────────────────
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _completing ? null : _markComplete,
              icon: _completing
                  ? const SizedBox(
                      width: 14, height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.green))
                  : const Icon(Icons.check_circle_outline, size: 16),
              label: Text(_completing ? 'Completing…' : 'Mark as Completed'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green.shade700,
                side: BorderSide(color: Colors.green.shade300),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  COMPLETED APPOINTMENTS LIST
// ════════════════════════════════════════════════════════════════
class _CompletedAppointmentList extends StatelessWidget {
  final List<dynamic> appointments;
  final List<dynamic> reviews;
  final Color         primary;

  const _CompletedAppointmentList({
    required this.appointments,
    required this.reviews,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final completed = appointments
        .where((a) => (a['status'] ?? '') == 'completed')
        .toList();

    if (completed.isEmpty) {
      return const _EmptyInfoCard(message: 'No completed appointments yet.');
    }

    return Column(
      children: completed.map((a) {
        // Match review by patientId
        final patientId = a['userId']?.toString() ?? '';
        Map<String, dynamic>? review;
        for (final r in reviews) {
          if ((r['patientId']?.toString() ?? '') == patientId) {
            review = r as Map<String, dynamic>;
            break;
          }
        }
        return _CompletedAppointmentTile(
          appt: a,
          review: review,
          primary: primary,
        );
      }).toList(),
    );
  }
}

class _CompletedAppointmentTile extends StatelessWidget {
  final dynamic                appt;
  final Map<String, dynamic>?  review;
  final Color                  primary;

  const _CompletedAppointmentTile({
    required this.appt,
    required this.review,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final patientName = (appt['patientName'] ?? 'Patient').toString();
    final date        = (appt['date']        ?? '—').toString();
    final time        = (appt['time']        ?? '—').toString();
    final symptoms    = (appt['symptoms']    ?? '—').toString();

    return Container(
      margin:  const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: Colors.green.shade400, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius:          22,
                backgroundColor: Colors.green.shade50,
                child: Text(
                  patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                      fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patientName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(date,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 10),
                      const Icon(Icons.access_time_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(time,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                      'Symptoms: $symptoms',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Completed badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:        Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        size: 11, color: Colors.green.shade700),
                    const SizedBox(width: 3),
                    Text('Completed',
                        style: TextStyle(
                            fontSize:   10,
                            fontWeight: FontWeight.bold,
                            color:      Colors.green.shade700)),
                  ],
                ),
              ),
            ],
          ),

          // ── Review section ────────────────────────────────────
          const SizedBox(height: 10),
          if (review != null) ...[
            const Divider(height: 1),
            const SizedBox(height: 10),
            Builder(builder: (context) {
              final r = review!;
              final comment = (r['comment'] ?? '').toString();
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '${r['rating']}/5',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      comment.isEmpty ? 'No comment left.' : '"$comment"',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }),
          ] else ...[
            Row(
              children: [
                Icon(Icons.star_border_rounded,
                    size: 15, color: Colors.grey.shade400),
                const SizedBox(width: 6),
                Text('No review yet',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  SET AVAILABILITY BOTTOM SHEET
// ════════════════════════════════════════════════════════════════
class _SetAvailabilitySheet extends StatefulWidget {
  final Color        primary;
  final VoidCallback onSaved;

  const _SetAvailabilitySheet({
    required this.primary,
    required this.onSaved,
  });

  @override
  State<_SetAvailabilitySheet> createState() => _SetAvailabilitySheetState();
}

class _SetAvailabilitySheetState extends State<_SetAvailabilitySheet> {
  String _day       = 'Mon';
  String _startTime = '09:00';
  String _endTime   = '17:00';
  int    _duration  = 30;
  bool   _saving    = false;

  static const _days     = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  static const _durations = [15, 30, 45, 60];

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final token = await StorageService.getToken();
      final res   = await http.post(
        Uri.parse('http://localhost:3000/availability'),
        headers: {
          'Content-Type':  'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'dayOfWeek':    _day,
          'startTime':    _startTime,
          'endTime':      _endTime,
          'slotDuration': _duration,
        }),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 || res.statusCode == 201) {
        widget.onSaved();
      } else {
        final body = json.decode(res.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(body['error'] ?? 'Failed to save')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left:   24,
        right:  24,
        top:    24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width:  40,
              height: 4,
              decoration: BoxDecoration(
                color:        Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Set Availability',
            style: TextStyle(
              fontSize:   18,
              fontWeight: FontWeight.bold,
              color:      widget.primary,
            ),
          ),
          const SizedBox(height: 20),

          // Day picker
          Text('Day of Week',
              style: TextStyle(color: widget.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _days
                .map((d) => ChoiceChip(
                      label:    Text(d),
                      selected: _day == d,
                      onSelected: (_) => setState(() => _day = d),
                      selectedColor: widget.primary,
                      labelStyle: TextStyle(
                        color: _day == d ? Colors.white : Colors.black87,
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),

          // Time row
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start Time',
                      style: TextStyle(
                          color:      widget.primary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 9, minute: 0),
                      );
                      if (t != null) {
                        setState(() => _startTime =
                            '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: widget.primary.withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        Icon(Icons.access_time_outlined,
                            color: widget.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(_startTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('End Time',
                      style: TextStyle(
                          color:      widget.primary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 17, minute: 0),
                      );
                      if (t != null) {
                        setState(() => _endTime =
                            '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: widget.primary.withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        Icon(Icons.access_time_outlined,
                            color: widget.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(_endTime,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 16),

          // Slot duration
          Text('Slot Duration',
              style: TextStyle(
                  color: widget.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _durations
                .map((d) => ChoiceChip(
                      label:    Text('${d}min'),
                      selected: _duration == d,
                      onSelected: (_) => setState(() => _duration = d),
                      selectedColor: widget.primary,
                      labelStyle: TextStyle(
                        color: _duration == d ? Colors.white : Colors.black87,
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width:  20,
                      child:  CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Save Availability',
                      style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  HELPERS — Loading / Empty states
// ════════════════════════════════════════════════════════════════
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child:   CircularProgressIndicator(),
        ),
      );
}

class _EmptyInfoCard extends StatelessWidget {
  final String message;
  const _EmptyInfoCard({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        width:   double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
      );
}

class _EmptyCard extends StatelessWidget {
  final String       message;
  final String       actionLabel;
  final VoidCallback onAction;
  final Color        primary;

  const _EmptyCard({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) => Container(
        width:   double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed:  onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      );
}
