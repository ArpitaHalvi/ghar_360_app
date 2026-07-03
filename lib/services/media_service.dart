import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_model.dart';
import '../utils/urls.dart';

class MediaService {
  // Fetch media items for a property, optionally filtered by mediaType
  // (IMAGE, VIDEO, VR360).
  static Future<List<MediaModel>> getMedia(
    String token,
    String propertyId, {
    String? mediaType,
  }) async {
    try {
      final response = await http.get(
        mediaUrl(propertyId, mediaType: mediaType),
        headers: {"Authorization": "Bearer $token"},
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          return (body['data'] as List)
              .map((item) => MediaModel.fromJson(item))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print("Media API Error: $e");
      return [];
    }
  }

  // Fetch image media items for a property.
  static Future<List<MediaModel>> getImages(
    String token,
    String propertyId,
  ) async {
    try {
      final response = await http.get(
        imagesUrl(propertyId),
        headers: {"Authorization": "Bearer $token"},
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          return (body['data'] as List)
              .map((item) => MediaModel.fromJson(item))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print("Images API Error: $e");
      return [];
    }
  }
}
