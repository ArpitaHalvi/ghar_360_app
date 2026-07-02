import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/tour_data.dart';
import '../../models/tour_model.dart';
import '../../widgets/minimap_widget.dart';
import '../../widgets/panorama_loader.dart';

class VirtualTourScreen extends StatefulWidget {
  const VirtualTourScreen({super.key});

  @override
  State<VirtualTourScreen> createState() => _VirtualTourScreenState();
}

class _VirtualTourScreenState extends State<VirtualTourScreen>
    with SingleTickerProviderStateMixin {
  TourScene _current = tourScenes[0];
  bool _transitioning = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _fadeCtrl.value = 1.0;
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _navigateTo(String id) async {
    if (_transitioning) return;
    final next = findScene(id);
    if (next == null) return;
    setState(() => _transitioning = true);
    await _fadeCtrl.reverse();
    setState(() => _current = next);
    await _fadeCtrl.forward();
    setState(() => _transitioning = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── PANORAMA ────────────────────────────────────────────────
          FadeTransition(
            opacity: _fadeAnim,
            child: PanoramaLoader(
              key: ValueKey(_current.id),
              scene: _current,
              onNavigate: _navigateTo,
            ),
          ),

          // ── TOP BAR ─────────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 28),
              child: Row(children: [
                const Icon(Icons.home, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _current.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Drag to look • Pinch to zoom • Tap arrows to move',
                      style: TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ],
                ),
              ]),
            ),
          ),

          // ── BOTTOM DESCRIPTION ───────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 30),
              child: Row(children: [
                const Icon(Icons.info_outline,
                    color: Colors.white54, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _current.description,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                ),
              ]),
            ),
          ),

          // ── ROOM MINIMAP ─────────────────────────────────────────────
          Positioned(
            top: 110, right: 14,
            child: MinimapWidget(
              scenes: tourScenes,
              currentSceneId: _current.id,
              onSceneTap: _navigateTo,
            ),
          ),

          // ── TRANSITION ───────────────────────────────────────────────
          if (_transitioning)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                    SizedBox(height: 12),
                    Text('Moving to next room...',
                        style: TextStyle(
                            color: Colors.white60, fontSize: 13)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}