// ================================================================
//  lib/widgets/doctor_card.dart
//  Doctor Appointment Booking App — Reusable Doctor Card Widget
// ================================================================
//
//  PURPOSE:
//    A Material Design card that displays a summary of one Doctor.
//    Used inside DoctorListScreen's ListView.builder.
//
//  VISUAL STRUCTURE:
//    ┌─────────────────────────────────────────────────┐
//    │  [Avatar]  Dr. Name              [View button]  │
//    │            Specialization                        │
//    │            ⭐ 4.8   💼 12 yrs                   │
//    └─────────────────────────────────────────────────┘
//
//  INPUTS:
//    doctor  → Doctor object to display
//    onView  → Callback invoked when "View" button is tapped
// ================================================================

import 'package:flutter/material.dart';

import '../models/doctor_model.dart';

/// Reusable card widget displaying a [Doctor] summary.
class DoctorCard extends StatelessWidget {
  /// The doctor whose data will be rendered.
  final Doctor doctor;

  /// Called when the user taps the "View" button.
  final VoidCallback onView;

  const DoctorCard({super.key, required this.doctor, required this.onView});

  // ── Helpers ───────────────────────────────────────────────────
  /// Returns the first two uppercase initials from the doctor's name.
  String _initials(String name) => name
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();

  /// Builds a star-rating row showing the numeric rating value.
  Widget _ratingRow(double rating) => Row(
        children: [
          // Filled stars
          ...List.generate(rating.floor(), (_) => const Icon(
                Icons.star_rounded,
                color: Colors.amber,
                size: 14,
              )),
          // Half star if applicable
          if (rating - rating.floor() >= 0.5)
            const Icon(Icons.star_half_rounded,
                color: Colors.amber, size: 14),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      // Card styling is inherited from ThemeData.cardTheme in main.dart
      margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Doctor avatar (initials-based) ─────────────────
            CircleAvatar(
              radius: 30,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                _initials(doctor.name),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // ── Doctor info ────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Doctor name
                  Text(
                    doctor.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),

                  // Specialization
                  Text(
                    doctor.specialization,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Rating + experience row
                  Row(
                    children: [
                      _ratingRow(doctor.rating),
                      const SizedBox(width: 10),
                      const Icon(Icons.work_outline_rounded,
                          size: 13, color: Colors.black45),
                      const SizedBox(width: 3),
                      Text(
                        '${doctor.experience} yrs',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // ── View Profile button ────────────────────────────
            ElevatedButton(
              onPressed: onView,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                textStyle: const TextStyle(fontSize: 12),
              ),
              child: const Text('View'),
            ),
          ],
        ),
      ),
    );
  }
}
