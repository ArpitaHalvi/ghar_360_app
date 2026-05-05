import 'dart:convert';
import 'package:ghar_360_app/utils/urls.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthService {
  Future<bool> registerUser(UserModel user) async {
    try {
      final response = await http.post(
        registerUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(user.toJson()),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        // Registration success - Now save the important bits to local storage
        await _saveUserSession(responseData['data']);
        return true;
      } else {
        print("Registration Error: ${responseData['message']}");
        return false;
      }
    } catch (e) {
      print("Network Error: $e");
      return false;
    }
  }

  // Save data to Shared Preferences
  Future<void> _saveUserSession(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', userData['id']);
    await prefs.setString('username', userData['username']);
    await prefs.setString('email', userData['email']);
    await prefs.setBool('isLoggedIn', true);
  }
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    try {
      final response = await http.post(
        loginUrl,
        body: jsonEncode({"email": email, "password": password}),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // PERMANENT STORAGE: Save session so user stays logged in after restart
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userData', jsonEncode(data['data']));

        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
