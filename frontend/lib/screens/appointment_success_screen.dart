import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../widgets/custom_button.dart';

class AppointmentSuccessScreen extends StatelessWidget {
  const AppointmentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appt = ModalRoute.of(context)!.settings.arguments as Appointment;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 8),

            // ── Animated success badge ────────────────────────────
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.green.shade200, width: 3),
              ),
              child: Icon(Icons.check_circle_rounded,
                  color: Colors.green.shade600, size: 64),
            ),
            const SizedBox(height: 16),

            const Text(
              'Appointment Booked!',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your booking has been confirmed successfully.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            // ── Section 1: Appointment details ────────────────────
            _SummarySection(
              icon: Icons.event_outlined,
              title: 'Appointment Details',
              color: const Color(0xFF1565C0),
              rows: [
                _RowData(Icons.medical_services_outlined, 'Doctor',
                    'Dr. ${appt.doctorName}'),
                _RowData(Icons.calendar_today_outlined, 'Date',
                    appt.formattedDate),
                _RowData(Icons.access_time_outlined, 'Time', appt.time),
                _RowData(Icons.notes_outlined, 'Reason', appt.symptoms),
              ],
            ),
            const SizedBox(height: 16),

            // ── Section 2: Patient details ────────────────────────
            _SummarySection(
              icon: Icons.person_outlined,
              title: 'Patient Details',
              color: Colors.teal.shade700,
              rows: [
                _RowData(Icons.person_outline, 'Name', appt.patientName),
                if (appt.age != null)
                  _RowData(Icons.cake_outlined, 'Age',
                      '${appt.age} years'),
                if (appt.gender != null)
                  _RowData(Icons.wc_outlined, 'Gender', appt.gender!),
                if (appt.bloodGroup != null)
                  _RowData(Icons.bloodtype_outlined, 'Blood Group',
                      appt.bloodGroup!),
              ],
            ),
            const SizedBox(height: 16),

            // ── Section 3: Medical info ───────────────────────────
            _SummarySection(
              icon: Icons.health_and_safety_outlined,
              title: 'Medical Info',
              color: Colors.purple.shade700,
              rows: [
                if (appt.medicalHistory != null &&
                    appt.medicalHistory!.isNotEmpty)
                  _RowData(Icons.medical_information_outlined,
                      'Medical History', appt.medicalHistory!),
                _RowData(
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
                  _RowData(Icons.emergency_outlined, 'Emergency Contact',
                      appt.emergencyContact!),
              ],
            ),
            const SizedBox(height: 28),

            // ── Go to Home ────────────────────────────────────────
            CustomButton(
              label: 'Go to Home',
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (route) => false),
              icon: Icons.home_outlined,
            ),
            const SizedBox(height: 12),

            // ── View All Appointments ─────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/history'),
                icon: const Icon(Icons.list_alt_outlined),
                label: const Text('View All Appointments'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Data holder for a single row
// ══════════════════════════════════════════════════════════════
class _RowData {
  final IconData icon;
  final String   label;
  final String   value;
  final Color?   valueColor;
  const _RowData(this.icon, this.label, this.value, {this.valueColor});
}

// ══════════════════════════════════════════════════════════════
//  Summary section card with a coloured header
// ══════════════════════════════════════════════════════════════
class _SummarySection extends StatelessWidget {
  final IconData       icon;
  final String         title;
  final Color          color;
  final List<_RowData> rows;

  const _SummarySection({
    required this.icon,
    required this.title,
    required this.color,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    // Don't render empty sections
    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coloured header bar
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                  bottom: BorderSide(
                      color: color.withValues(alpha: 0.2))),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Rows
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Column(
              children: rows
                  .map((r) => _SummaryRow(
                        icon: r.icon,
                        label: r.label,
                        value: r.value,
                        valueColor: r.valueColor,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Single label-value row inside a section
// ══════════════════════════════════════════════════════════════
class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color?   valueColor;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 13, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
