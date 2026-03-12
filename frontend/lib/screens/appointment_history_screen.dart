// ================================================================
//  lib/screens/appointment_history_screen.dart
// ================================================================

import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../services/api_service.dart';

class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({super.key});

  @override
  State<AppointmentHistoryScreen> createState() =>
      _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState
    extends State<AppointmentHistoryScreen> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchAppointments();
  }

  void _reload() => setState(() => _future = ApiService.fetchAppointments());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading appointments:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          final appointments = snapshot.data ?? [];
          if (appointments.isEmpty) return const _EmptyState();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (_, i) => _AppointmentCard(
                  appointment: appointments[i],
                  onDeleted: _reload,
                ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Empty state
// ══════════════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_outlined,
              size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No appointments yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('Book your first appointment to see it here.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, '/doctors'),
            icon: const Icon(Icons.search),
            label: const Text('Find a Doctor'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Expandable appointment card
// ══════════════════════════════════════════════════════════════
class _AppointmentCard extends StatefulWidget {
  final Appointment appointment;
  final VoidCallback onDeleted;
  const _AppointmentCard({
    required this.appointment,
    required this.onDeleted,
  });

  @override
  State<_AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<_AppointmentCard> {
  bool _expanded = false;
  bool _cancelling = false;

  /// Returns true if the appointment date+time is in the past.
  bool get _isPast {
    final appt = widget.appointment;
    try {
      // date is "YYYY-MM-DD", time is like "09:00" or "11:00 AM"
      final datePart = DateTime.tryParse(appt.date)?.toLocal();
      if (datePart == null) return false;

      // Normalise time → 24-hr HH:mm
      int hour = 0, minute = 0;
      final t = appt.time.trim().toUpperCase();
      if (t.contains('AM') || t.contains('PM')) {
        // 12-hour format
        final cleaned = t.replaceAll('AM', '').replaceAll('PM', '').trim();
        final parts = cleaned.split(':');
        hour   = int.parse(parts[0]);
        minute = parts.length > 1 ? int.parse(parts[1]) : 0;
        if (t.contains('PM') && hour != 12) hour += 12;
        if (t.contains('AM') && hour == 12) hour = 0;
      } else {
        // 24-hour format "HH:mm"
        final parts = t.split(':');
        hour   = int.parse(parts[0]);
        minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      }

      final apptDateTime = DateTime(
        datePart.year, datePart.month, datePart.day, hour, minute,
      );
      return DateTime.now().isAfter(apptDateTime);
    } catch (_) {
      return false;
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  // ── Review bottom sheet ───────────────────────────────────────
  Future<void> _showReviewSheet() async {
    final appt = widget.appointment;
    if (appt.doctorId == null) return;

    int pickedRating = 5;
    final commentCtrl = TextEditingController();
    bool submitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 22),
                      const SizedBox(width: 8),
                      Text('Rate Dr. ${appt.doctorName}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Star row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      return GestureDetector(
                        onTap: () => setSheet(() => pickedRating = star),
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            star <= pickedRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: Colors.amber,
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      ['', 'Poor', 'Fair', 'Good', 'Very Good', 'Excellent']
                          [pickedRating],
                      style: TextStyle(
                          color: Colors.amber.shade700,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Comment field
                  TextField(
                    controller: commentCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Add a comment (optional)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitting
                          ? null
                          : () async {
                              setSheet(() => submitting = true);
                              try {
                                await ApiService.submitReview(
                                  doctorId: appt.doctorId!,
                                  rating:   pickedRating,
                                  comment:  commentCtrl.text.trim(),
                                );
                                if (sheetCtx.mounted) {
                                  Navigator.pop(sheetCtx);
                                }
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(
                                    content:
                                        Text('Review submitted! Thank you.'),
                                    backgroundColor: Colors.green,
                                  ));
                                }
                              } catch (e) {
                                setSheet(() => submitting = false);
                                if (sheetCtx.mounted) {
                                  ScaffoldMessenger.of(sheetCtx)
                                      .showSnackBar(SnackBar(
                                    content: Text(e
                                        .toString()
                                        .replaceFirst('Exception: ', '')),
                                    backgroundColor: Colors.red.shade700,
                                  ));
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white),
                            )
                          : const Text('Submit Review',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    commentCtrl.dispose();
  }

  Future<void> _cancelAppointment() async {
    final appt = widget.appointment;
    if (appt.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Appointment'),
        content: Text(
          'Cancel your appointment with Dr. ${appt.doctorName} on ${appt.formattedDate} at ${appt.time}?\n\nThis cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep It'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade700),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _cancelling = true);
    try {
      await ApiService.deleteAppointment(appt.id!);
      widget.onDeleted();
    } catch (e) {
      if (mounted) {
        setState(() => _cancelling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appt = widget.appointment;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Always-visible header ───────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Doctor avatar
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF1565C0),
                        child: Text(
                          _initials(appt.doctorName),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dr. ${appt.doctorName}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 12,
                                    color: Color(0xFF1565C0)),
                                const SizedBox(width: 3),
                                Text(appt.time,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF1565C0))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Date chip
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1565C0)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              appt.formattedDate,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF1565C0),
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (appt.status == 'completed')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.green.shade300,
                                    width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_outline,
                                      size: 10,
                                      color: Colors.green.shade700),
                                  const SizedBox(width: 3),
                                  Text('Completed',
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            )
                          else if (appt.status == 'cancelled')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.red.shade300, width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.cancel_outlined,
                                      size: 10,
                                      color: Colors.red.shade700),
                                  const SizedBox(width: 3),
                                  Text('Cancelled',
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Quick info strip — always visible
                  Row(
                    children: [
                      _QuickChip(
                          icon: Icons.person_outline,
                          label: appt.patientName),
                      const SizedBox(width: 8),
                      if (appt.gender != null)
                        _QuickChip(
                            icon: Icons.wc_outlined,
                            label: appt.gender!),
                      if (appt.age != null) ...[
                        const SizedBox(width: 8),
                        _QuickChip(
                            icon: Icons.cake_outlined,
                            label: '${appt.age} yrs'),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Expandable details panel ────────────────────────────
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16)),
                border: Border(
                    top: BorderSide(
                        color: Colors.grey.shade200)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Appointment details ───────────────────────
                  _DetailSection(
                    color: const Color(0xFF1565C0),
                    icon: Icons.event_note_outlined,
                    title: 'Appointment',
                    rows: [
                      _DetailRow(Icons.notes_outlined, 'Reason',
                          appt.symptoms),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ── Patient details ───────────────────────────
                  _DetailSection(
                    color: Colors.teal.shade700,
                    icon: Icons.person_outlined,
                    title: 'Patient',
                    rows: [
                      if (appt.bloodGroup != null)
                        _DetailRow(Icons.bloodtype_outlined,
                            'Blood Group', appt.bloodGroup!),
                      if (appt.medicalHistory != null &&
                          appt.medicalHistory!.isNotEmpty)
                        _DetailRow(
                            Icons.medical_information_outlined,
                            'Medical History',
                            appt.medicalHistory!),
                      _DetailRow(
                        Icons.health_and_safety_outlined,
                        'Insurance',
                        appt.hasMedicalInsurance
                            ? 'Covered${appt.insuranceProvider != null && appt.insuranceProvider!.isNotEmpty ? ' — ${appt.insuranceProvider}' : ''}'
                            : 'Not covered',
                        valueColor: appt.hasMedicalInsurance
                            ? Colors.green.shade700
                            : Colors.grey,
                      ),
                      if (appt.emergencyContact != null &&
                          appt.emergencyContact!.isNotEmpty)
                        _DetailRow(
                            Icons.emergency_outlined,
                            'Emergency Contact',
                            appt.emergencyContact!),
                    ],
                  ),

                  // ── Cancel / Rate button — swaps based on status/time ───────
                  if (appt.id != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: appt.status == 'completed'
                          // ── Completed: show Rate Doctor ──────────────
                          ? (appt.doctorId != null
                              ? OutlinedButton.icon(
                                  onPressed: _showReviewSheet,
                                  icon: const Icon(
                                      Icons.star_rounded,
                                      size: 16),
                                  label: const Text('Rate Doctor'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        Colors.amber.shade800,
                                    side: BorderSide(
                                        color: Colors.amber.shade400),
                                    backgroundColor:
                                        Colors.amber.shade50,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10),
                                  ),
                                )
                              : const SizedBox.shrink())
                          : appt.status == 'cancelled'
                              // ── Cancelled: nothing to show ──────────
                              ? const SizedBox.shrink()
                              : _isPast
                                  // ── Past but not yet marked complete: Rate or nothing ──
                                  ? (appt.doctorId != null
                                      ? OutlinedButton.icon(
                                          onPressed: _showReviewSheet,
                                          icon: const Icon(
                                              Icons.star_rounded,
                                              size: 16),
                                          label: const Text('Rate Doctor'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                Colors.amber.shade800,
                                            side: BorderSide(
                                                color:
                                                    Colors.amber.shade400),
                                            backgroundColor:
                                                Colors.amber.shade50,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10)),
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 10),
                                          ),
                                        )
                                      : const SizedBox.shrink())
                                  // ── Future: show Cancel ─────────────────
                                  : OutlinedButton.icon(
                                      onPressed:
                                          _cancelling ? null : _cancelAppointment,
                                      icon: _cancelling
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.red),
                                            )
                                          : const Icon(Icons.cancel_outlined,
                                              size: 16),
                                      label: Text(_cancelling
                                          ? 'Cancelling…'
                                          : 'Cancel Appointment'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red.shade700,
                                        side: BorderSide(
                                            color: Colors.red.shade300),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                    ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Small chip for the always-visible quick-info strip
// ══════════════════════════════════════════════════════════════
class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String   label;
  const _QuickChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Section header + rows inside the expanded panel
// ══════════════════════════════════════════════════════════════
class _DetailSection extends StatelessWidget {
  final Color             color;
  final IconData          icon;
  final String            title;
  final List<_DetailRow>  rows;

  const _DetailSection({
    required this.color,
    required this.icon,
    required this.title,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final visibleRows =
        rows.where((r) => r.value.isNotEmpty).toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Text(title,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ...visibleRows,
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Single label + value row inside a detail section
// ══════════════════════════════════════════════════════════════
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color?   valueColor;

  const _DetailRow(this.icon, this.label, this.value,
      {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

