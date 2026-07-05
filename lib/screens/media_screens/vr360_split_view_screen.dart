import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

/// Shows 360° panorama photo(s) split into two mirrored halves, each
/// driven by the phone's gyroscope, for viewing through a VR headset
/// (e.g. Google Cardboard) with the phone in landscape.
///
/// Since the phone is inside the headset there's no way to touch the
/// screen, so touch panning is disabled entirely (the gyroscope is the
/// only input) and, when there's more than one photo, they auto-advance
/// on a timer instead of needing a "next" tap.
class Vr360SplitViewScreen extends StatefulWidget {
  final List<String> imageUrls;

  const Vr360SplitViewScreen({super.key, required this.imageUrls});

  @override
  State<Vr360SplitViewScreen> createState() => _Vr360SplitViewScreenState();
}

class _Vr360SplitViewScreenState extends State<Vr360SplitViewScreen> {
  int _index = 0;
  Timer? _autoAdvanceTimer;

  bool get _isPlaylist => widget.imageUrls.length > 1;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (_isPlaylist) _scheduleAutoAdvance();
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(const Duration(seconds: 15), () {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % widget.imageUrls.length);
      _scheduleAutoAdvance();
    });
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget _buildEye() {
    return PanoramaViewer(
      key: ValueKey(widget.imageUrls[_index]),
      sensorControl: SensorControl.orientation,
      interactive: false,
      child: Image.network(widget.imageUrls[_index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Row(
            children: [
              Expanded(child: ClipRect(child: _buildEye())),
              Container(width: 1, color: Colors.black),
              Expanded(child: ClipRect(child: _buildEye())),
            ],
          ),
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
                  "${_index + 1} / ${widget.imageUrls.length}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
