import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Plays a property's video(s) split into two mirrored halves (left/right),
/// formatted for viewing through a VR headset (e.g. Google Cardboard) with
/// the phone placed in landscape.
///
/// When more than one video is available, they auto-advance one after
/// another and loop back to the first — once the phone is inside the
/// headset there's no way to reach an on-screen "next" button, so playback
/// must be fully hands-free.
class VRHeadsetViewScreen extends StatefulWidget {
  final List<String> videoUrls;

  const VRHeadsetViewScreen({super.key, required this.videoUrls});

  @override
  State<VRHeadsetViewScreen> createState() => _VRHeadsetViewScreenState();
}

class _VRHeadsetViewScreenState extends State<VRHeadsetViewScreen> {
  late VideoPlayerController _controller;
  int _currentIndex = 0;
  bool _initialized = false;
  bool _error = false;
  bool _showControls = true;

  bool get _isPlaylist => widget.videoUrls.length > 1;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = _createController(_currentIndex);
    _initController();
  }

  VideoPlayerController _createController(int index) {
    return VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrls[index]),
    );
  }

  void _initController() {
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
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
              if (_isPlaylist)
                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(
                    child: Text(
                      "Video ${_currentIndex + 1} / ${widget.videoUrls.length}",
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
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
