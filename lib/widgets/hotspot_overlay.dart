import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/tour_model.dart';
import 'hotspot_button.dart';

class HotspotOverlay extends StatelessWidget {
  final List<Hotspot> hotspots;
  final double currentLon;
  final double currentLat;
  final double fov;
  final void Function(String) onNavigate;

  const HotspotOverlay({
    super.key,
    required this.hotspots,
    required this.currentLon,
    required this.currentLat,
    required this.fov,
    required this.onNavigate,
  });

  /// Projects a (longitude, latitude) point onto the screen.
  /// Returns null if behind the viewer.
  Offset? _project(double hsLon, double hsLat, Size screen) {
    final double w = screen.width;
    final double h = screen.height;
    final double aspect = w / h;
    final double halfFovRad = (fov / 2) * math.pi / 180.0;

    // Convert hotspot spherical coords to 3D vector
    final double hsLonRad = hsLon * math.pi / 180.0;
    final double hsLatRad = hsLat * math.pi / 180.0;

    final double hx = math.cos(hsLatRad) * math.sin(hsLonRad);
    final double hy = math.sin(hsLatRad);
    final double hz = math.cos(hsLatRad) * math.cos(hsLonRad);

    // Rotate by negative current view (inverse camera transform)
    final double camLonRad = currentLon * math.pi / 180.0;
    final double camLatRad = currentLat * math.pi / 180.0;

    // Inverse yaw
    final double cosLon = math.cos(-camLonRad);
    final double sinLon = math.sin(-camLonRad);
    final double rx1 = cosLon * hx + sinLon * hz;
    final double ry1 = hy;
    final double rz1 = -sinLon * hx + cosLon * hz;

    // Inverse pitch
    final double cosLat = math.cos(camLatRad);
    final double sinLat = math.sin(camLatRad);
    final double rx2 = rx1;
    final double ry2 = cosLat * ry1 - sinLat * rz1;
    final double rz2 = sinLat * ry1 + cosLat * rz1;

    // Behind the camera?
    if (rz2 <= 0.01) return null;

    // Project to screen
    final double px = (rx2 / rz2) / (math.tan(halfFovRad) * aspect);
    final double py = -(ry2 / rz2) / math.tan(halfFovRad);

    // NDC to pixel
    final double sx = (px * 0.5 + 0.5) * w;
    final double sy = (py * 0.5 + 0.5) * h;

    // Off-screen?
    if (sx < -80 || sx > w + 80 || sy < -80 || sy > h + 80) return null;

    return Offset(sx, sy);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: hotspots.map((hs) {
        final pos = _project(hs.longitude, hs.latitude, size);
        if (pos == null) return const SizedBox.shrink();
        return Positioned(
          left: pos.dx - 40,
          top: pos.dy - 50,
          child: HotspotButton(
            label: hs.label,
            icon: hs.icon,
            onTap: () => onNavigate(hs.targetSceneId),
          ),
        );
      }).toList(),
    );
  }
}