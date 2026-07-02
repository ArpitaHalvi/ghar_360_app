import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tour_model.dart';
import '../utils/urls.dart';

class TourService {
  /// Fetches all 360° scenes for a property from the backend.
  ///
  /// Expected response:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "propertyId": "...",
  ///     "scenes": [
  ///       {
  ///         "id": "living_room",
  ///         "title": "Living Room",
  ///         "description": "Main living area",
  ///         "imageUrl": "https://cdn.example.com/.../living_room.jpg",
  ///         "hotspots": [
  ///           {
  ///             "targetSceneId": "kitchen",
  ///             "longitude": 45.0,
  ///             "latitude": -10.0,
  ///             "label": "Kitchen",
  ///             "icon": "kitchen"
  ///           }
  ///         ]
  ///       }
  ///     ]
  ///   }
  /// }
  ///
  /// The [icon] field is a string key (e.g. "kitchen", "bed", "bathroom").
  /// See tour_model.dart's _iconMap for all supported values.
  Future<List<TourScene>> fetchTour(String propertyId, String accessToken) async {
    final response = await http.get(
      tourUrl(propertyId),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load tour (${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Tour fetch returned success=false');
    }

    final data = body['data'] as Map<String, dynamic>;
    final sceneList = data['scenes'] as List<dynamic>;
    return sceneList
        .map((s) => TourScene.fromJson(s as Map<String, dynamic>))
        .toList();
  }
}
