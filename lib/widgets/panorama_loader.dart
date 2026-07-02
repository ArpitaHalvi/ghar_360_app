import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/tour_model.dart';
import 'sphere_panorama.dart';
import 'hotspot_overlay.dart';

class PanoramaLoader extends StatefulWidget {
  final TourScene scene;
  final void Function(String) onNavigate;

  const PanoramaLoader({
    super.key,
    required this.scene,
    required this.onNavigate,
  });

  @override
  State<PanoramaLoader> createState() => _PanoramaLoaderState();
}

class _PanoramaLoaderState extends State<PanoramaLoader> {
  ui.Image? _image;
  String? _error;
  bool _loading = true;
  double _progress = 0;

  // Key to access SpherePanorama's state (lon/lat)
  final GlobalKey<SpherePanoramaState> _sphereKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(PanoramaLoader old) {
    super.didUpdateWidget(old);
    if (old.scene.imageUrl != widget.scene.imageUrl) {
      setState(() {
        _image = null;
        _error = null;
        _loading = true;
        _progress = 0;
      });
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    try {
      // Download with progress tracking
      final request = http.Request('GET', Uri.parse(widget.scene.imageUrl));
      final response = await http.Client().send(request);
      final total = response.contentLength ?? 0;
      final List<int> bytes = [];

      await for (final chunk in response.stream) {
        bytes.addAll(chunk);
        if (total > 0 && mounted) {
          setState(() => _progress = bytes.length / total);
        }
      }

      // Decode to ui.Image for CustomPainter
      final codec = await ui.instantiateImageCodec(
        Uint8List.fromList(bytes),
      );
      final frame = await codec.getNextFrame();

      if (mounted) {
        setState(() {
          _image = frame.image;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  double _lon = 0, _lat = 0, _fov = 90;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: _progress > 0 ? _progress : null,
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _progress > 0
                    ? 'Loading ${widget.scene.title}...\n${(_progress * 100).toStringAsFixed(0)}%'
                    : 'Connecting...',
                textAlign: TextAlign.center,
                style:
                const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white38, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Could not load panorama.\nCheck your internet connection.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                    _progress = 0;
                  });
                  _loadImage();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style:
                ElevatedButton.styleFrom(backgroundColor: Colors.white24),
              ),
            ],
          ),
        ),
      );
    }

    return SpherePanorama(
      key: _sphereKey,
      image: _image!,
      onViewChanged: (lon, lat) => setState(() {
        _lon = lon;
        _lat = lat;
      }),
      child: HotspotOverlay(
        hotspots: widget.scene.hotspots,
        currentLon: _lon,
        currentLat: _lat,
        fov: _fov,
        onNavigate: widget.onNavigate,
      ),
    );
  }
}