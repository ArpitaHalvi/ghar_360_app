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
      _userData = jsonDecode(storedUser);
      notifyListeners();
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