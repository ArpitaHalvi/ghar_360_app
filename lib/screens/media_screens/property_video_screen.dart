import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Plays a property's video(s) normally — single view, no split-screen
/// or VR treatment. Only the VR 360° photos get the headset split-screen
/// view; videos are just watched normally, with the screen orientation
/// locked to match each video's own portrait/landscape aspect ratio.
class PropertyVideoScreen extends StatefulWidget {
  final List<String> videoUrls;

  const PropertyVideoScreen({super.key, required this.videoUrls});

  @override
  State<PropertyVideoScreen> createState() => _PropertyVideoScreenState();
}

class _PropertyVideoScreenState extends State<PropertyVideoScreen> {
  late VideoPlayerController _controller;
  int _currentIndex = 0;
  bool _initialized = false;
  bool _error = false;
  bool _showControls = true;

  bool get _isPlaylist => widget.videoUrls.length > 1;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = _createController(_currentIndex);
    _initController();
  }

  VideoPlayerController _createController(int index) {
    return VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrls[index]),
    );
  }

  // Lock the screen to whichever orientation matches the video itself,
  // rather than always forcing landscape — a portrait-shot video should
  // play with the phone upright.
  void _applyOrientationForVideo() {
    final size = _controller.value.size;
    final isPortraitVideo = size.height >= size.width;
    SystemChrome.setPreferredOrientations(
      isPortraitVideo
          ? [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]
          : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    );
  }

  void _initController() {
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
      _applyOrientationForVideo();
      if (_isPlaylist) {
        _controller.addListener(_onVideoProgress);
      } else {
        _controller.setLooping(true);
      }
      _controller.play();
    }).catchError((_) {
      if (!mounted) return;
      setState(() => _error = true);
    });
  }

  void _onVideoProgress() {
    final value = _controller.value;
    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _playNext();
    }
  }

  void _playNext() {
    final oldController = _controller;
    oldController.removeListener(_onVideoProgress);

    final nextIndex = (_currentIndex + 1) % widget.videoUrls.length;
    final newController = _createController(nextIndex);

    setState(() {
      _currentIndex = nextIndex;
      _initialized = false;
      _error = false;
      _controller = newController;
    });

    _initController();
    oldController.dispose();
  }

  @override
  void dispose() {
    _controller.removeListener(_onVideoProgress);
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
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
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
              if (_isPlaylist)
                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(
                    child: Text(
                      "Video ${_currentIndex + 1} / ${widget.videoUrls.length}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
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
