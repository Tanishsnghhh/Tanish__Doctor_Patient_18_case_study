// ================================================================
//  lib/widgets/input_field.dart
//  Doctor Appointment Booking App — Reusable Input Field
// ================================================================
//
//  PURPOSE:
//    Wraps TextFormField with consistent styling and optional
//    validation.  Used by LoginScreen, BookAppointmentScreen.
//
//  INPUTS:
//    label        → Field label / hint
//    controller   → TextEditingController from the parent
//    validator    → Optional FormField validator callback
//    keyboardType → Input type (email, number, text, etc.)
//    obscureText  → true for password fields
//    maxLines     → Lines visible (1 for single-line, >1 for multiline)
//    prefixIcon   → Optional leading icon inside the field
// ================================================================

import 'package:flutter/material.dart';

/// Reusable, styled TextFormField widget.
class InputField extends StatelessWidget {
  /// Hint / label text shown inside and above the field.
  final String label;

  /// Controller that manages the field's text value.
  final TextEditingController controller;

  /// Optional validator; returns an error string or null.
  final String? Function(String?)? validator;

  /// Keyboard type to display (default: plain text).
  final TextInputType keyboardType;

  /// Whether to mask the text for password entry.
  final bool obscureText;

  /// Number of visible lines.  >1 enables multiline input.
  final int maxLines;

  /// Optional icon shown at the start of the field.
  final IconData? prefixIcon;

  const InputField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLines = 1,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines, // obscure forces single line
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        // Prefix icon if provided
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        // Rounded outline border (normal state)
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        // Slightly elevated fill for visual grouping
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
