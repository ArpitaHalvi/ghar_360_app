import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/panorama_hotspot_model.dart';

/// Persists user-placed 360 panorama hotspots on-device, keyed by
/// property and the source image they were placed on. The backend has
/// no hotspot endpoint, so this is the only place this data lives.
class PanoramaHotspotStorage {
  static String _key(String propertyId) => 'panorama_hotspots_$propertyId';

  // sourceImageUrl -> hotspots placed on that image
  static Future<Map<String, List<PanoramaHotspot>>> load(
    String propertyId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(propertyId));
    if (raw == null) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (imageUrl, list) => MapEntry(
        imageUrl,
        (list as List)
            .map((e) => PanoramaHotspot.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  static Future<void> save(
    String propertyId,
    Map<String, List<PanoramaHotspot>> hotspotsByImage,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = hotspotsByImage.map(
      (imageUrl, hotspots) =>
          MapEntry(imageUrl, hotspots.map((h) => h.toJson()).toList()),
    );
    await prefs.setString(_key(propertyId), jsonEncode(encoded));
  }
}
