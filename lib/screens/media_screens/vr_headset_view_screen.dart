import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Plays a single video split into two mirrored halves (left/right),
/// formatted for viewing through a VR headset (e.g. Google Cardboard)
/// with the phone placed in landscape.
class VRHeadsetViewScreen extends StatefulWidget {
  final String videoUrl;
  final String? title;

  const VRHeadsetViewScreen({super.key, required this.videoUrl, this.title});

  @override
  State<VRHeadsetViewScreen> createState() => _VRHeadsetViewScreenState();
}

class _VRHeadsetViewScreenState extends State<VRHeadsetViewScreen> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _error = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _initialized = true);
        _controller.setLooping(true);
        _controller.play();
      }).catchError((_) {
        if (!mounted) return;
        setState(() => _error = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _togglePlayback() {
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  Widget _buildEye() {
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller.value.size.width,
        height: _controller.value.size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          children: [
            if (_error)
              const Center(
                child: Text(
                  "Could not load video.\nCheck your internet connection.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              )
            else if (!_initialized)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            else
              Row(
                children: [
                  Expanded(child: ClipRect(child: _buildEye())),
                  Container(width: 1, color: Colors.black),
                  Expanded(child: ClipRect(child: _buildEye())),
                ],
              ),

            if (_showControls) ...[
              Positioned(
                top: 12,
                left: 12,
                child: SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              if (_initialized && !_error)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: IconButton(
                      iconSize: 42,
                      icon: Icon(
                        _controller.value.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: Colors.white,
                      ),
                      onPressed: _togglePlayback,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
