// ================================================================
//  lib/models/doctor_model.dart
//  Doctor Appointment Booking App — Doctor Data Model
// ================================================================
//
//  Maps the MongoDB Doctor document fields returned by GET /doctors.
//  MongoDB fields: _id, fullName, specialization, experienceYears,
//                  rating, consultationFee, hospitalAffiliation,
//                  bio, verificationStatus, isActive
// ================================================================

/// Immutable data class representing a Doctor from MongoDB.
class Doctor {
  /// MongoDB ObjectId string.
  final String id;

  /// Full name, e.g. "Alice Sharma".
  final String name;

  /// Medical specialization, e.g. "Cardiologist".
  final String specialization;

  /// Years of clinical experience.
  final int experience;

  /// Patient rating on a 0.0–5.0 scale.
  final double rating;

  /// Consultation fee in currency units.
  final double consultationFee;

  /// Hospital or clinic name.
  final String hospitalAffiliation;

  /// Short biography / about text.
  final String bio;

  /// Verification status: 'pending' | 'approved' | 'rejected'.
  final String verificationStatus;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.experience,
    required this.rating,
    required this.consultationFee,
    required this.hospitalAffiliation,
    required this.bio,
    required this.verificationStatus,
  });

  // ── Factory constructor ────────────────────────────────────────
  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id:                   (json['_id'] ?? json['id'] ?? '').toString(),
      name:                 (json['fullName'] ?? json['name'] ?? 'Unknown Doctor').toString(),
      specialization:       (json['specialization'] ?? 'General Physician').toString(),
      experience:           (json['experienceYears'] as num?)?.toInt() ??
                            (json['experience'] as num?)?.toInt() ?? 0,
      rating:               (json['rating'] as num?)?.toDouble() ?? 0.0,
      consultationFee:      (json['consultationFee'] as num?)?.toDouble() ?? 0.0,
      hospitalAffiliation:  (json['hospitalAffiliation'] ?? '').toString(),
      bio:                  (json['bio'] ?? '').toString(),
      verificationStatus:   (json['verificationStatus'] ?? 'pending').toString(),
    );
  }

  @override
  String toString() =>
      'Doctor(id: $id, name: $name, spec: $specialization, '
      'exp: ${experience}yrs, rating: $rating)';
}

