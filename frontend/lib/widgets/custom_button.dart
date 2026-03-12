// ================================================================
//  lib/widgets/custom_button.dart
//  Doctor Appointment Booking App — Reusable Full-Width Button
// ================================================================
//
//  PURPOSE:
//    A full-width ElevatedButton with consistent rounded styling
//    applied throughout the app (Login, Book, Success screens).
//
//  INPUTS:
//    label      → Button text
//    onPressed  → Tap callback
//    color      → Optional override for button background colour
//    icon       → Optional leading icon
// ================================================================

import 'package:flutter/material.dart';

/// Full-width, consistently-styled action button.
class CustomButton extends StatelessWidget {
  /// Text displayed on the button.
  final String label;

  /// Callback invoked when the button is tapped.
  final VoidCallback onPressed;

  /// Optional background colour override.
  /// Defaults to the app's primary colour (blue) when null.
  final Color? color;

  /// Optional icon displayed to the left of the label.
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,  // stretch to full available width
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,  // null → uses ThemeData default (blue)
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        // Show icon + label, or label only
        child: icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(fontSize: 16)),
                ],
              )
            : Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
