import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthResult {
  final String token;
  final String role;           // 'patient' or 'doctor'
  final Map<String, dynamic> user;

  AuthResult({required this.token, required this.role, required this.user});
}

class AuthService {
  static const String _apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const Duration _timeout = Duration(seconds: 10);

  static Uri _baseUri() {
    if (_apiBaseUrl.trim().isNotEmpty) {
      return Uri.parse(_apiBaseUrl.trim());
    }
    final base = (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
    return Uri.parse(base);
  }

  static Uri _endpoint(String path) {
    final base = _baseUri().toString().replaceAll(RegExp(r'\/+$'), '');
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$p');
  }

  // ── Patient Register ──────────────────────────────────────────
  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String phoneNumber = '',
    String gender = '',
    String dateOfBirth = '',
    String bloodGroup = '',
    String city = '',
    String state = '',
    String country = 'India',
    String pincode = '',
    String emergencyContactName = '',
    String emergencyContactPhone = '',
    String medicalHistory = '',
    List<String> allergies = const [],
  }) async {
    final res = await http
        .post(
          _endpoint('/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'name':                   name.trim(),
            'email':                  email.trim(),
            'password':               password,
            'phoneNumber':            phoneNumber,
            'gender':                 gender,
            'dateOfBirth':            dateOfBirth,
            'bloodGroup':             bloodGroup,
            'city':                   city,
            'state':                  state,
            'country':                country,
            'pincode':                pincode,
            'emergencyContactName':   emergencyContactName,
            'emergencyContactPhone':  emergencyContactPhone,
            'medicalHistory':         medicalHistory,
            'allergies':              allergies,
          }),
        )
        .timeout(_timeout);

    final Map<String, dynamic> body =
        json.decode(res.body) as Map<String, dynamic>;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return AuthResult(
        token: body['token'] as String,
        role:  body['role']  as String? ?? 'patient',
        user:  body['user']  as Map<String, dynamic>,
      );
    }
    throw Exception(body['error'] ?? 'Register failed');
  }

  // ── Patient Login ─────────────────────────────────────────────
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          _endpoint('/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'email': email.trim(), 'password': password}),
        )
        .timeout(_timeout);

    final Map<String, dynamic> body =
        json.decode(res.body) as Map<String, dynamic>;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return AuthResult(
        token: body['token'] as String,
        role:  body['role']  as String? ?? 'patient',
        user:  body['user']  as Map<String, dynamic>,
      );
    }
    throw Exception(body['error'] ?? 'Login failed');
  }

  // ── Doctor Register ───────────────────────────────────────────
  static Future<AuthResult> doctorRegister({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
    required String medicalLicenseNumber,
    required String specialization,
    String gender = '',
    String dateOfBirth = '',
    int experienceYears = 0,
    String hospitalAffiliation = '',
    double consultationFee = 0,
    String bio = '',
    List<String> languagesSpoken = const ['English'],
  }) async {
    final res = await http
        .post(
          _endpoint('/auth/doctor/register'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'fullName':             fullName.trim(),
            'email':                email.trim(),
            'password':             password,
            'phoneNumber':          phoneNumber.trim(),
            'gender':               gender,
            'dateOfBirth':          dateOfBirth,
            'medicalLicenseNumber': medicalLicenseNumber.trim(),
            'specialization':       specialization,
            'experienceYears':      experienceYears,
            'hospitalAffiliation':  hospitalAffiliation,
            'consultationFee':      consultationFee,
            'bio':                  bio,
            'languagesSpoken':      languagesSpoken,
          }),
        )
        .timeout(_timeout);

    final Map<String, dynamic> body =
        json.decode(res.body) as Map<String, dynamic>;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return AuthResult(
        token: body['token']  as String,
        role:  'doctor',
        user:  body['doctor'] as Map<String, dynamic>,
      );
    }
    throw Exception(body['error'] ?? 'Doctor registration failed');
  }

  // ── Doctor Login ──────────────────────────────────────────────
  static Future<AuthResult> doctorLogin({
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          _endpoint('/auth/doctor/login'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'email': email.trim(), 'password': password}),
        )
        .timeout(_timeout);

    final Map<String, dynamic> body =
        json.decode(res.body) as Map<String, dynamic>;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return AuthResult(
        token: body['token']  as String,
        role:  'doctor',
        user:  body['doctor'] as Map<String, dynamic>,
      );
    }
    throw Exception(body['error'] ?? 'Doctor login failed');
  }
}

