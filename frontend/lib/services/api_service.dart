// ================================================================
//  lib/services/api_service.dart
//  Doctor Appointment Booking App — HTTP REST API Service
// ================================================================

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/doctor_model.dart';
import '../models/appointment_model.dart';
import 'storage_service.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 10);

  /// Resolves the correct base URL for the current platform.
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  // ── Auth headers ──────────────────────────────────────────────
  static Future<Map<String, String>> _authHeaders() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Fetch doctor list from MongoDB ────────────────────────────
  /// Fetches all active doctors from the backend.
  /// Optional [specialization] filters by category.
  /// Optional [search] filters by name / specialization text.
  static Future<List<Doctor>> fetchDoctors({
    String? specialization,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    if (specialization != null && specialization != 'All') {
      queryParams['specialization'] = specialization;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final uri = Uri.parse('$_baseUrl/doctors')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await http.get(uri).timeout(_timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data
          .map((item) => Doctor.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load doctors (${response.statusCode})');
  }

  // ── Book appointment ──────────────────────────────────────────
  /// Posts a new appointment to MongoDB via the backend.
  /// Sends the JWT so the server links it to the logged-in user.
  /// Returns the created [Appointment] on success.
  static Future<Appointment> bookAppointment(Appointment appt) async {
    final headers = await _authHeaders();
    final response = await http
        .post(
          Uri.parse('$_baseUrl/appointments'),
          headers: headers,
          body: json.encode(appt.toJson()),
        )
        .timeout(_timeout);

    final body = json.decode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201) {
      return Appointment.fromJson(body);
    }
    throw Exception(body['error'] ?? 'Failed to book appointment');
  }

  // ── Fetch user's appointments ─────────────────────────────────
  /// Returns all appointments for the logged-in user from MongoDB.
  static Future<List<Appointment>> fetchAppointments() async {
    final headers = await _authHeaders();
    final response = await http
        .get(
          Uri.parse('$_baseUrl/appointments'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data
          .map((item) => Appointment.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    final body = json.decode(response.body) as Map<String, dynamic>;
    throw Exception(body['error'] ?? 'Failed to fetch appointments');
  }

  // ── Delete appointment ────────────────────────────────────────
  /// Deletes the appointment with [id] from MongoDB.
  static Future<void> deleteAppointment(String id) async {
    final headers = await _authHeaders();
    final response = await http
        .delete(
          Uri.parse('$_baseUrl/appointments/$id'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      final body = json.decode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Failed to delete appointment');
    }
  }

  // ── Mark appointment complete (doctor only) ───────────────────
  /// Sets the appointment status to 'completed' via PATCH.
  static Future<void> markAppointmentComplete(String id) async {
    final headers = await _authHeaders();
    final response = await http
        .patch(
          Uri.parse('$_baseUrl/appointments/$id/complete'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      final body = json.decode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Failed to mark appointment complete');
    }
  }

  // ── Submit review ─────────────────────────────────────────────
  /// Posts a review for [doctorId] with [rating] (1–5) and optional [comment].
  static Future<void> submitReview({
    required String doctorId,
    required int rating,
    String comment = '',
  }) async {
    final headers = await _authHeaders();
    final response = await http
        .post(
          Uri.parse('$_baseUrl/reviews'),
          headers: headers,
          body: json.encode({
            'doctorId': doctorId,
            'rating':   rating,
            'comment':  comment,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201) {
      final body = json.decode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Failed to submit review');
    }
  }

  // ── Fetch reviews for a doctor ────────────────────────────────
  /// Returns all reviews for the given [doctorId].
  static Future<List<Map<String, dynamic>>> fetchReviews(String doctorId) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/reviews/$doctorId'))
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load reviews');
  }
}
