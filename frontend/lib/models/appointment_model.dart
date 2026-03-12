// ================================================================
//  lib/models/appointment_model.dart
//  Doctor Appointment Booking App — Appointment Data Model
// ================================================================

/// Immutable data class representing a booked appointment.
class Appointment {
  final String? id;
  final String? doctorId;   // MongoDB _id of the Doctor (null for static doctors)
  final String  doctorName;
  final String  patientName;
  final String  date;
  final String  time;
  final String  symptoms;
  final String  status;     // 'pending' | 'confirmed' | 'completed' | 'cancelled'

  // Extended patient details
  final int?    age;
  final String? gender;           // 'Male' | 'Female' | 'Other'
  final String? bloodGroup;       // 'A+', 'B-', etc.
  final String? medicalHistory;   // prior conditions / allergies
  final bool    hasMedicalInsurance;
  final String? insuranceProvider;
  final String? emergencyContact; // name + phone

  const Appointment({
    this.id,
    this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.date,
    required this.time,
    required this.symptoms,
    this.status = 'pending',
    this.age,
    this.gender,
    this.bloodGroup,
    this.medicalHistory,
    this.hasMedicalInsurance = false,
    this.insuranceProvider,
    this.emergencyContact,
  });

  // ── Serialization ─────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
        if (doctorId != null) 'doctorId': doctorId,
        'doctorName':           doctorName,
        'patientName':          patientName,
        'date':                 date,
        'time':                 time,
        'symptoms':             symptoms,
        if (age != null)              'age':               age,
        if (gender != null)           'gender':            gender,
        if (bloodGroup != null)       'bloodGroup':        bloodGroup,
        if (medicalHistory != null)   'medicalHistory':    medicalHistory,
        'hasMedicalInsurance':        hasMedicalInsurance,
        if (insuranceProvider != null) 'insuranceProvider': insuranceProvider,
        if (emergencyContact != null)  'emergencyContact':  emergencyContact,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id:                   (json['_id'] ?? json['id'])?.toString(),
        doctorId:             json['doctorId']?.toString(),
        doctorName:           json['doctorName']       as String? ?? '',
        patientName:          json['patientName']      as String? ?? '',
        date:                 json['date']             as String? ?? '',
        time:                 json['time']             as String? ?? '',
        symptoms:             json['symptoms']         as String? ?? '',
        status:               json['status']           as String? ?? 'pending',
        age:                  json['age']              as int?,
        gender:               json['gender']           as String?,
        bloodGroup:           json['bloodGroup']       as String?,
        medicalHistory:       json['medicalHistory']   as String?,
        hasMedicalInsurance:  (json['hasMedicalInsurance'] as bool?) ?? false,
        insuranceProvider:    json['insuranceProvider'] as String?,
        emergencyContact:     json['emergencyContact']  as String?,
      );

  // ── Helpers ───────────────────────────────────────────────────
  String get formattedDate =>
      DateTime.tryParse(date)?.toLocal().toString().split(' ')[0] ?? date;

  @override
  String toString() =>
      'Appointment(id: $id, doctor: $doctorName, patient: $patientName, '
      'date: $date, time: $time)';
}
