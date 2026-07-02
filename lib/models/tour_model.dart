import 'package:flutter/material.dart';

// Maps string icon names from the backend to Flutter IconData.
// Add more entries here as your backend supports new room types.
final _iconMap = <String, IconData>{
  'kitchen': Icons.kitchen,
  'bed': Icons.bed,
  'bedroom': Icons.bed,
  'bathroom': Icons.bathroom,
  'living': Icons.weekend,
  'living_room': Icons.weekend,
  'balcony': Icons.balcony,
  'garage': Icons.garage,
  'stairs': Icons.stairs,
  'dining': Icons.dining,
  'office': Icons.computer,
  'garden': Icons.yard,
};

class Hotspot {
  final String targetSceneId;

  /// Longitude: -180 to 180 (left/right in the panorama)
  final double longitude;

  /// Latitude: -90 to 90 (up/down in the panorama)
  final double latitude;

  final String label;
  final IconData icon;

  const Hotspot({
    required this.targetSceneId,
    required this.longitude,
    required this.latitude,
    required this.label,
    this.icon = Icons.arrow_circle_up,
  });

  factory Hotspot.fromJson(Map<String, dynamic> json) {
    return Hotspot(
      targetSceneId: json['targetSceneId'] as String,
      longitude: (json['longitude'] as num).toDouble(),
      latitude: (json['latitude'] as num).toDouble(),
      label: json['label'] as String,
      icon: _iconMap[json['icon'] as String? ?? ''] ?? Icons.arrow_circle_up,
    );
  }
}

class TourScene {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<Hotspot> hotspots;

  const TourScene({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.hotspots = const [],
  });

  factory TourScene.fromJson(Map<String, dynamic> json) {
    final hotspotList = (json['hotspots'] as List<dynamic>? ?? [])
        .map((h) => Hotspot.fromJson(h as Map<String, dynamic>))
        .toList();
    return TourScene(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String,
      hotspots: hotspotList,
    );
  }
}
