// ================================================================
//  lib/services/storage_service.dart
//  Doctor Appointment Booking App — Local Storage Service
// ================================================================
//
//  PURPOSE:
//    Persists auth credentials (JWT token + user info) to SharedPreferences
//    so the user stays logged in between sessions.
//    Appointment data is now stored in MongoDB via the backend API.
//    StorageService only handles local auth state.
//
//  KEYS:
//    auth_token  → JWT string returned on login / register
//    auth_user   → JSON-encoded user map { _id, name, email }
// ================================================================

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  // ── Storage keys ──────────────────────────────────────────────
  static const String _tokenKey = 'auth_token';
  static const String _userKey  = 'auth_user';
  static const String _roleKey  = 'auth_role';

  // ── Save auth after login / register ─────────────────────────
  /// Persists [token], [role] and [user] map to SharedPreferences.
  static Future<void> saveAuth({
    required String token,
    required Map<String, dynamic> user,
    String role = 'patient',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey,  json.encode(user));
    await prefs.setString(_roleKey,  role);
  }

  // ── Read stored auth token ────────────────────────────────────
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ── Read stored role ──────────────────────────────────────────
  /// Returns 'patient' or 'doctor'.
  static Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey) ?? 'patient';
  }

  // ── Read stored user info ─────────────────────────────────────
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    return json.decode(raw) as Map<String, dynamic>;
  }

  // ── Get user ID ───────────────────────────────────────────────
  static Future<String?> getUserId() async {
    final user = await getUser();
    return user?['_id'] as String?;
  }

  // ── Check if logged in ────────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ── Clear auth (logout) ───────────────────────────────────────
  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_roleKey);
  }
}

