import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/auth_user.dart';

/// Persists the signed-in [AuthUser] on device using [SharedPreferences] so
/// users stay logged in across app restarts until they explicitly log out
/// or uninstall/clear app data.
abstract final class LocalSessionStorage {
  static const String _sessionKey = 'funmela_persisted_auth_user_v1';

  static Future<void> saveUser(AuthUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    } catch (_) {
      // Safely ignore storage errors in headless/test environments.
    }
  }

  static Future<AuthUser?> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final user = AuthUser.fromJson(decoded);
      if (user.id.isEmpty) return null;
      return user;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {
      // Safely ignore storage errors in headless/test environments.
    }
  }
}
