/// A user-placed marker on a 360 panorama image that links to another
/// image in the same property's gallery. The backend has no concept of
/// hotspots, so these are created by tapping the panorama and are
/// persisted locally on the device.
class PanoramaHotspot {
  final double longitude;
  final double latitude;
  final String targetImageUrl;

  PanoramaHotspot({
    required this.longitude,
    required this.latitude,
    required this.targetImageUrl,
  });

  Map<String, dynamic> toJson() => {
    'longitude': longitude,
    'latitude': latitude,
    'targetImageUrl': targetImageUrl,
  };

  factory PanoramaHotspot.fromJson(Map<String, dynamic> json) {
    return PanoramaHotspot(
      longitude: (json['longitude'] as num).toDouble(),
      latitude: (json['latitude'] as num).toDouble(),
      targetImageUrl: json['targetImageUrl'] as String,
    );
  }
}
