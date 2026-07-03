import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/urls.dart';

class LocationService {
  // Returns a map of stateCode -> stateName
  static Future<Map<String, String>> getStates(String token) async {
    try {
      final response = await http.get(
        statesUrl,
        headers: {"Authorization": "Bearer $token"},
      );
      print("Location API Response (states): ${response.body}");
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          return Map<String, String>.from(body['data']);
        }
      }
      return {};
    } catch (e) {
      print("Location API Error (states): $e");
      return {};
    }
  }

  // Returns a map of cityCode -> cityName for the given state code
  static Future<Map<String, String>> getCities(
    String token,
    String stateCode,
  ) async {
    try {
      final response = await http.get(
        citiesUrl(stateCode),
        headers: {"Authorization": "Bearer $token"},
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          return Map<String, String>.from(body['data']);
        }
      }
      return {};
    } catch (e) {
      print("Location API Error (cities): $e");
      return {};
    }
  }
}
