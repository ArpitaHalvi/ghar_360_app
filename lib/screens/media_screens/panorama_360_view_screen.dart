import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../widgets/sphere_panorama.dart';

/// Full-screen 360 degree pannable viewer for a property's photos,
/// reusing the equirectangular sphere renderer built for the virtual tour.
class Panorama360ViewScreen extends StatefulWidget {
  final List<String> imageUrls;

  const Panorama360ViewScreen({super.key, required this.imageUrls});

  @override
  State<Panorama360ViewScreen> createState() => _Panorama360ViewScreenState();
}

class _Panorama360ViewScreenState extends State<Panorama360ViewScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _PanoramaImageLoader(
            key: ValueKey(widget.imageUrls[_index]),
            imageUrl: widget.imageUrls[_index],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    if (widget.imageUrls.length > 1)
                      Text(
                        "${_index + 1} / ${widget.imageUrls.length}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.imageUrls.length > 1)
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed:
                        _index > 0 ? () => setState(() => _index--) : null,
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed:
                        _index < widget.imageUrls.length - 1
                            ? () => setState(() => _index++)
                            : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PanoramaImageLoader extends StatefulWidget {
  final String imageUrl;

  const _PanoramaImageLoader({super.key, required this.imageUrl});

  @override
  State<_PanoramaImageLoader> createState() => _PanoramaImageLoaderState();
}

class _PanoramaImageLoaderState extends State<_PanoramaImageLoader> {
  ui.Image? _image;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await http.get(Uri.parse(widget.imageUrl));
      final codec = await ui.instantiateImageCodec(
        Uint8List.fromList(response.bodyBytes),
      );
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _image = frame.image;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (_error || _image == null) {
      return const Center(
        child: Text(
          "Could not load image.\nCheck your internet connection.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
      );
    }
    return SpherePanorama(image: _image!, child: const SizedBox.shrink());
  }
}
