import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// True spherical 360° panorama renderer.
/// Uses equirectangular → sphere projection so you can look
/// UP, DOWN, LEFT, RIGHT — full 360°×180°.
class SpherePanorama extends StatefulWidget {
  final ui.Image image;
  final double sensitivity;

  /// Called every frame with current (longitude, latitude)
  final void Function(double lon, double lat)? onViewChanged;

  /// Child widgets rendered on top (for hotspots)
  final Widget child;

  const SpherePanorama({
    super.key,
    required this.image,
    required this.child,
    this.sensitivity = 0.3,
    this.onViewChanged,
  });

  @override
  State<SpherePanorama> createState() => SpherePanoramaState();
}

class SpherePanoramaState extends State<SpherePanorama>
    with SingleTickerProviderStateMixin {
  double _lon = 0.0;  // horizontal: -180 to 180
  double _lat = 0.0;  // vertical: -85 to 85
  double _fov = 90.0; // field of view in degrees

  // For inertia (momentum after fling)
  double _velLon = 0.0;
  double _velLat = 0.0;
  late AnimationController _inertiaCtrl;

  // Expose current view angles for hotspot calculation
  double get lon => _lon;
  double get lat => _lat;
  double get fov => _fov;

  @override
  void initState() {
    super.initState();
    _inertiaCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_applyInertia);
  }

  @override
  void dispose() {
    _inertiaCtrl.dispose();
    super.dispose();
  }

  void _applyInertia() {
    if (_velLon.abs() < 0.01 && _velLat.abs() < 0.01) {
      _inertiaCtrl.stop();
      return;
    }
    setState(() {
      _lon += _velLon;
      _lat = (_lat + _velLat).clamp(-85.0, 85.0);
      _normalizeLon();
      _velLon *= 0.92; // friction
      _velLat *= 0.92;
    });
    widget.onViewChanged?.call(_lon, _lat);
  }

  void _normalizeLon() {
    if (_lon > 180) _lon -= 360;
    if (_lon < -180) _lon += 360;
  }

  void _onPanUpdate(DragUpdateDetails d, Size size) {
    _inertiaCtrl.stop();
    setState(() {
      _lon -= d.delta.dx * widget.sensitivity * (_fov / 90.0);
      _lat = (_lat + d.delta.dy * widget.sensitivity * (_fov / 90.0))
          .clamp(-85.0, 85.0);
      _normalizeLon();
      _velLon = -d.delta.dx * widget.sensitivity * 0.5;
      _velLat = d.delta.dy * widget.sensitivity * 0.5;
    });
    widget.onViewChanged?.call(_lon, _lat);
  }

  void _onPanEnd(DragEndDetails d) {
    _inertiaCtrl.forward(from: 0);
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    setState(() {
      _fov = (_fov / d.scale).clamp(30.0, 120.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return GestureDetector(
        onPanUpdate: (d) => _onPanUpdate(d, size),
        onPanEnd: _onPanEnd,
        onScaleUpdate: _onScaleUpdate,
        child: Stack(
          children: [
            // ── SPHERE RENDERER ──────────────────────────────────────
            CustomPaint(
              size: size,
              painter: _EquirectangularPainter(
                image: widget.image,
                lon: _lon,
                lat: _lat,
                fov: _fov,
              ),
            ),
            // ── HOTSPOTS (child) ─────────────────────────────────────
            widget.child,
          ],
        ),
      );
    });
  }
}

/// Renders an equirectangular panorama using scanline ray-casting.
/// Each screen pixel is mapped back to its (u,v) on the panorama texture.
class _EquirectangularPainter extends CustomPainter {
  final ui.Image image;
  final double lon; // degrees
  final double lat; // degrees
  final double fov; // degrees

  _EquirectangularPainter({
    required this.image,
    required this.lon,
    required this.lat,
    required this.fov,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // We draw the panorama as a scrolled/warped crop of the equirectangular
    // image. For a proper feel we use a perspective-correct scanline approach.

    final double w = size.width;
    final double h = size.height;

    // Convert angles to radians
    final double lonRad = lon * math.pi / 180.0;
    final double latRad = lat * math.pi / 180.0;
    final double halfFovRad = (fov / 2) * math.pi / 180.0;

    // Image dimensions
    final double imgW = image.width.toDouble();
    final double imgH = image.height.toDouble();

    // Sample resolution — higher = sharper but slower
    // We use a tile-based approach for performance
    const int tilesX = 64;
    const int tilesY = 32;

    final double tileW = w / tilesX;
    final double tileH = h / tilesY;

    for (int ty = 0; ty < tilesY; ty++) {
      for (int tx = 0; tx < tilesX; tx++) {
        // Screen center of this tile
        final double sx = (tx + 0.5) * tileW;
        final double sy = (ty + 0.5) * tileH;

        // Normalized device coords (-1 to 1)
        final double ndcX = (sx / w) * 2.0 - 1.0;
        final double ndcY = 1.0 - (sy / h) * 2.0;

        // Ray direction in camera space
        final double aspect = w / h;
        final double rayX = ndcX * math.tan(halfFovRad) * aspect;
        final double rayY = ndcY * math.tan(halfFovRad);
        final double rayZ = 1.0;

        // Rotate ray by current view (lon = yaw, lat = pitch)
        // Yaw rotation (around Y axis)
        final double cosLon = math.cos(lonRad);
        final double sinLon = math.sin(lonRad);
        final double rx1 = cosLon * rayX + sinLon * rayZ;
        final double ry1 = rayY;
        final double rz1 = -sinLon * rayX + cosLon * rayZ;

        // Pitch rotation (around X axis)
        final double cosLat = math.cos(-latRad);
        final double sinLat = math.sin(-latRad);
        final double rx2 = rx1;
        final double ry2 = cosLat * ry1 - sinLat * rz1;
        final double rz2 = sinLat * ry1 + cosLat * rz1;

        // Convert ray to spherical coordinates
        final double len = math.sqrt(rx2 * rx2 + ry2 * ry2 + rz2 * rz2);
        final double theta = math.asin((ry2 / len).clamp(-1.0, 1.0));
        final double phi = math.atan2(rx2, rz2);

        // Map to UV on equirectangular image
        final double u = (phi / (2 * math.pi) + 0.5) % 1.0;
        final double v = 0.5 - theta / math.pi;

        // Sample pixel from panorama image
        final int px = (u * imgW).toInt().clamp(0, image.width - 1);
        final int py = (v * imgH).toInt().clamp(0, image.height - 1);

        // Draw the tile using a src rect from the image
        final srcRect = Rect.fromLTWH(
          px.toDouble(),
          py.toDouble(),
          (imgW / tilesX).clamp(1, imgW - px).toDouble(),
          (imgH / tilesY).clamp(1, imgH - py).toDouble(),
        );
        final dstRect = Rect.fromLTWH(
          tx * tileW,
          ty * tileH,
          tileW + 1,
          tileH + 1,
        );

        canvas.drawImageRect(image, srcRect, dstRect, Paint());
      }
    }
  }

  @override
  bool shouldRepaint(_EquirectangularPainter old) =>
      old.lon != lon || old.lat != lat || old.fov != fov || old.image != image;
}