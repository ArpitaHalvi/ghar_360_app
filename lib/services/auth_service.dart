import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../utils/urls.dart';

class AuthService {
  // We keep this private because only AuthService should touch the disk directly
  Future<void> _saveToDisk(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userData', jsonEncode(userData));
    await prefs.setBool('isLoggedIn', true);
    if (userData['accessToken'] != null) {
      await prefs.setString('accessToken', userData['accessToken']);
    }
  }

  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    try {
      print("API function triggered...");
      print("Username: $username Password: $password");
      final response = await http.post(
        loginUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );
      // print("Response from login API: $response");

      final data = jsonDecode(response.body);
      // print("data from login: $data");

      if (response.statusCode == 200 && data['success'] == true) {
        // Save to disk first
        await _saveToDisk(data['data']);
        return data;
      }
      return data;
    } catch (e) {
      return null;
    }
  }

  Future<http.Response> logoutUser(String token) async {
    try {
      final response = await http.post(
        logoutUrl,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        // Include the status code and response body so the real server-side reason is visible
        throw Exception('Server error (${response.statusCode}): Failed to logout - ${response.body}');
      }
    } on http.ClientException catch (e) {
      // Specifically catch network/client-side issues
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      // Catch any other unexpected errors
      throw Exception('An unexpected error occurred: $e');
    }
  }
}