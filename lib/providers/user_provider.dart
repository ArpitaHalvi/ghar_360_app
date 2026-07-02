import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider with ChangeNotifier {
  Map<String, dynamic>? _userData;

  Map<String, dynamic>? get userData => _userData;

  // Check if user is logged in
  bool get isAuthenticated => _userData != null;

  // 1. Set User (Called during Login)
  void setUser(Map<String, dynamic> data) {
    _userData = data;
    notifyListeners();
  }

  // 2. Load User (Called when App Starts)
  Future<void> initializeUser() async {
    final prefs = await SharedPreferences.getInstance();
    String? storedUser = prefs.getString('userData');

    if (storedUser != null) {
      final data = jsonDecode(storedUser);
      final token = data['accessToken'] as String?;
      if (token != null && !_isTokenExpired(token)) {
        _userData = data;
      } else {
        // Cached token is expired/invalid - drop it so the user lands on the login screen
        await prefs.clear();
        _userData = null;
      }
      notifyListeners();
    }
  }

  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload['exp'];
      if (exp is! int) return true;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
      return DateTime.now().toUtc().isAfter(expiry);
    } catch (_) {
      return true;
    }
  }

  // 3. Logout
  Future<void> logout() async {
    _userData = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}