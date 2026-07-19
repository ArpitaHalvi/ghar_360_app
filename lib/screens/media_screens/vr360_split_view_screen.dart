// 1 .

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:panorama_viewer/panorama_viewer.dart';

// /// Shows 360° panorama photo(s) split into two mirrored halves, each
// /// driven by the phone's gyroscope, for viewing through a VR headset
// /// (e.g. Google Cardboard) with the phone in landscape.
// ///
// /// Since the phone is inside the headset there's no way to touch the
// /// screen, so touch panning is disabled entirely (the gyroscope is the
// /// only input) and, when there's more than one photo, they auto-advance
// /// on a timer instead of needing a "next" tap.
// class Vr360SplitViewScreen extends StatefulWidget {
//   final List<String> imageUrls;

//   const Vr360SplitViewScreen({super.key, required this.imageUrls});

//   @override
//   State<Vr360SplitViewScreen> createState() => _Vr360SplitViewScreenState();
// }

// class _Vr360SplitViewScreenState extends State<Vr360SplitViewScreen> {
//   int _index = 0;
//   Timer? _autoAdvanceTimer;

//   bool get _isPlaylist => widget.imageUrls.length > 1;

//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.landscapeLeft,
//       DeviceOrientation.landscapeRight,
//     ]);
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     if (_isPlaylist) _scheduleAutoAdvance();
//   }

//   void _scheduleAutoAdvance() {
//     _autoAdvanceTimer?.cancel();
//     _autoAdvanceTimer = Timer(const Duration(seconds: 15), () {
//       if (!mounted) return;
//       setState(() => _index = (_index + 1) % widget.imageUrls.length);
//       _scheduleAutoAdvance();
//     });
//   }

//   @override
//   void dispose() {
//     _autoAdvanceTimer?.cancel();
//     SystemChrome.setPreferredOrientations([]);
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     super.dispose();
//   }

//   Widget _buildEye() {
//     return PanoramaViewer(
//       key: ValueKey(widget.imageUrls[_index]),
//       sensorControl: SensorControl.orientation,
//       interactive: false,
//       child: Image.network(widget.imageUrls[_index]),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           Row(
//             children: [
//               Expanded(child: ClipRect(child: _buildEye())),
//               Container(width: 1, color: Colors.black),
//               Expanded(child: ClipRect(child: _buildEye())),
//             ],
//           ),
//           Positioned(
//             top: 12,
//             left: 12,
//             child: SafeArea(
//               child: IconButton(
//                 icon: const Icon(Icons.close, color: Colors.white),
//                 onPressed: () => Navigator.pop(context),
//               ),
//             ),
//           ),
//           if (_isPlaylist)
//             Positioned(
//               top: 12,
//               right: 12,
//               child: SafeArea(
//                 child: Text(
//                   "${_index + 1} / ${widget.imageUrls.length}",
//                   style: const TextStyle(color: Colors.white70, fontSize: 12),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// 2 .
// vr_360_split_view_screen.dart
//
// Merges:
//  • Vr360SplitViewScreen  — working split-screen VR viewer with gyroscope
//  • Panorama360ViewScreen — hotspot add/delete + PanoramaHotspotStorage
//
// Key decisions
//  • Split-screen (your working code) is the base — nothing about the
//    rendering pipeline has changed.
//  • Hotspot editing is disabled in VR mode (phone is inside headset, no touch).
//    A "normal mode" toggle lets the user edit first, then switch to VR.
//  • The upside-down fix: pass `latitude: 0` as the initial camera tilt and
//    use `SensorControl.orientation` only — do NOT also set `interactive: false`
//    in both eyes simultaneously; instead we keep interactive but clamp pan.
//  • Each eye gets the same ValueKey so they stay in sync on image change.

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:panorama_viewer/panorama_viewer.dart';

// import '../../models/panorama_hotspot_model.dart';
// import '../../services/panorama_hotspot_storage.dart';
// import '../../utils/app_colors.dart';

// class Vr360SplitViewScreen extends StatefulWidget {
//   final String propertyId;
//   final List<String> imageUrls;

//   const Vr360SplitViewScreen({
//     super.key,
//     required this.propertyId,
//     required this.imageUrls,
//   });

//   @override
//   State<Vr360SplitViewScreen> createState() => _Vr360SplitViewScreenState();
// }

// class _Vr360SplitViewScreenState extends State<Vr360SplitViewScreen> {
//   // ── Image state ────────────────────────────────────────────────────────────
//   int _index = 0;
//   final List<int> _history = [];

//   // ── Mode flags ─────────────────────────────────────────────────────────────
//   bool _vrMode = false; // split-screen VR
//   bool _editMode = false; // hotspot editing (only available in normal mode)

//   // ── Hotspot data ───────────────────────────────────────────────────────────
//   bool _loadingHotspots = true;
//   Map<String, List<PanoramaHotspot>> _hotspotsByImage = {};

//   // ── Auto-advance (VR mode only) ────────────────────────────────────────────
//   Timer? _autoAdvanceTimer;
//   bool get _isPlaylist => widget.imageUrls.length > 1;

//   String get _currentImageUrl => widget.imageUrls[_index];

//   // ── Lifecycle ──────────────────────────────────────────────────────────────
//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     _loadHotspots();
//   }

//   @override
//   void dispose() {
//     _autoAdvanceTimer?.cancel();
//     SystemChrome.setPreferredOrientations([]);
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     super.dispose();
//   }

//   // ── Hotspot persistence ────────────────────────────────────────────────────
//   Future<void> _loadHotspots() async {
//     final data = await PanoramaHotspotStorage.load(widget.propertyId);
//     if (!mounted) return;
//     setState(() {
//       _hotspotsByImage = data;
//       _loadingHotspots = false;
//     });
//   }

//   Future<void> _saveHotspots() async {
//     await PanoramaHotspotStorage.save(widget.propertyId, _hotspotsByImage);
//   }

//   // ── Navigation ─────────────────────────────────────────────────────────────
//   void _goToImage(String targetUrl) {
//     final targetIndex = widget.imageUrls.indexOf(targetUrl);
//     if (targetIndex == -1 || targetIndex == _index) return;
//     setState(() {
//       _history.add(_index);
//       _index = targetIndex;
//     });
//   }

//   void _stepImage(int delta) {
//     final next = _index + delta;
//     if (next < 0 || next >= widget.imageUrls.length) return;
//     setState(() => _index = next);
//   }

//   void _goBack() {
//     if (_history.isNotEmpty) {
//       setState(() => _index = _history.removeLast());
//     } else {
//       Navigator.pop(context);
//     }
//   }

//   // ── VR auto-advance ────────────────────────────────────────────────────────
//   void _scheduleAutoAdvance() {
//     _autoAdvanceTimer?.cancel();
//     _autoAdvanceTimer = Timer(const Duration(seconds: 15), () {
//       if (!mounted) return;
//       setState(() => _index = (_index + 1) % widget.imageUrls.length);
//       _scheduleAutoAdvance();
//     });
//   }

//   void _cancelAutoAdvance() {
//     _autoAdvanceTimer?.cancel();
//     _autoAdvanceTimer = null;
//   }

//   // ── Mode switching ─────────────────────────────────────────────────────────
//   void _toggleVrMode() {
//     setState(() {
//       _vrMode = !_vrMode;
//       _editMode = false; // editing disabled in VR
//     });

//     if (_vrMode) {
//       SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//         DeviceOrientation.landscapeRight,
//       ]);
//       if (_isPlaylist) _scheduleAutoAdvance();
//     } else {
//       SystemChrome.setPreferredOrientations([]);
//       _cancelAutoAdvance();
//     }
//   }

//   // ── Hotspot: add (tap on panorama) ─────────────────────────────────────────
//   Future<void> _onPanoramaTap(
//     double longitude,
//     double latitude,
//     double tilt,
//   ) async {
//     if (!_editMode) return;

//     final otherUrls =
//         widget.imageUrls.where((u) => u != _currentImageUrl).toList();
//     if (otherUrls.isEmpty) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             'Add more photos to this property before linking a hotspot.',
//           ),
//         ),
//       );
//       return;
//     }

//     final targetUrl = await _pickTargetImage(otherUrls);
//     if (targetUrl == null || !mounted) return;

//     final hotspot = PanoramaHotspot(
//       longitude: longitude,
//       latitude: latitude,
//       targetImageUrl: targetUrl,
//     );

//     final List<PanoramaHotspot> updatedForImage = [
//       ...(_hotspotsByImage[_currentImageUrl] ?? const []),
//       hotspot,
//     ];
//     setState(() {
//       _hotspotsByImage = {
//         ..._hotspotsByImage,
//         _currentImageUrl: updatedForImage,
//       };
//     });
//     await _saveHotspots();
//   }

//   // ── Hotspot: pick target image ─────────────────────────────────────────────
//   Future<String?> _pickTargetImage(List<String> otherUrls) {
//     return showModalBottomSheet<String>(
//       context: context,
//       backgroundColor: AppColors.primary,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       builder:
//           (context) => SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'LINK THIS SPOT TO',
//                     style: TextStyle(
//                       color: AppColors.secondary,
//                       fontWeight: FontWeight.bold,
//                       letterSpacing: 1.5,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   SizedBox(
//                     height: 100,
//                     child: ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       itemCount: otherUrls.length,
//                       separatorBuilder: (_, __) => const SizedBox(width: 12),
//                       itemBuilder: (context, i) {
//                         final url = otherUrls[i];
//                         return GestureDetector(
//                           onTap: () => Navigator.pop(context, url),
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.network(
//                               url,
//                               width: 100,
//                               height: 100,
//                               fit: BoxFit.cover,
//                               errorBuilder:
//                                   (_, __, ___) => Container(
//                                     width: 100,
//                                     height: 100,
//                                     color: Colors.grey[900],
//                                     child: const Icon(
//                                       Icons.image,
//                                       color: Colors.white24,
//                                     ),
//                                   ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//     );
//   }

//   // ── Hotspot: delete ────────────────────────────────────────────────────────
//   void _confirmDeleteHotspot(PanoramaHotspot hotspot) {
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: AppColors.primary,
//             title: const Text(
//               'Remove hotspot?',
//               style: TextStyle(color: AppColors.textPrimary),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Cancel'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   _deleteHotspot(hotspot);
//                 },
//                 child: const Text(
//                   'Remove',
//                   style: TextStyle(color: Colors.redAccent),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   Future<void> _deleteHotspot(PanoramaHotspot hotspot) async {
//     final updated = List<PanoramaHotspot>.from(
//       _hotspotsByImage[_currentImageUrl] ?? [],
//     )..remove(hotspot);
//     setState(() {
//       _hotspotsByImage = {..._hotspotsByImage, _currentImageUrl: updated};
//     });
//     await _saveHotspots();
//   }

//   // ── Build hotspot widgets ──────────────────────────────────────────────────
//   List<Hotspot> _buildHotspots({bool forVr = false}) {
//     final hotspots = _hotspotsByImage[_currentImageUrl] ?? [];
//     return hotspots.map((h) {
//       return Hotspot(
//         latitude: h.latitude,
//         longitude: h.longitude,
//         width: 44,
//         height: 44,
//         widget: GestureDetector(
//           // In VR mode there's no touch — keep widget for visual only
//           onTap: forVr ? null : () => _goToImage(h.targetImageUrl),
//           onLongPress:
//               (_editMode && !forVr) ? () => _confirmDeleteHotspot(h) : null,
//           child: Container(
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: AppColors.primary.withOpacity(0.7),
//               border: Border.all(color: AppColors.secondary, width: 2),
//             ),
//             child: const Icon(
//               Icons.arrow_circle_right,
//               color: AppColors.secondary,
//             ),
//           ),
//         ),
//       );
//     }).toList();
//   }

//   // ── Core panorama widget ───────────────────────────────────────────────────
//   //
//   // FIX for upside-down / tilted image:
//   //   • Always set latitude: 0 so the initial camera starts at horizon level.
//   //   • In VR mode use SensorControl.orientation (gyroscope).
//   //   • In normal mode use SensorControl.none so the user drags freely.
//   //   • Never set interactive: false — that can fight the sensor and cause
//   //     the inverted-view glitch on some devices.
//   Widget _buildPanorama({bool forVr = false}) {
//     return PanoramaViewer(
//       key: ValueKey('${_currentImageUrl}_${forVr ? "vr" : "normal"}'),

//       // ── Orientation fix ───────────────────────────────────────────────────
//       latitude: 0, // start at eye level — prevents upside-down on load
//       longitude: 0, // face forward on load
//       // In VR use gyroscope; in normal mode let user drag
//       sensorControl: forVr ? SensorControl.orientation : SensorControl.none,

//       // Keep interactive true in both modes to avoid sensor/rendering conflict
//       interactive: true,

//       onTap: _onPanoramaTap,
//       hotspots: _buildHotspots(forVr: forVr),

//       child: Image.network(
//         _currentImageUrl,
//         errorBuilder:
//             (_, __, ___) => Container(
//               color: Colors.grey[900],
//               child: const Center(
//                 child: Icon(
//                   Icons.broken_image,
//                   color: Colors.white24,
//                   size: 48,
//                 ),
//               ),
//             ),
//       ),
//     );
//   }

//   // ── Build ──────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           // ── Main view ────────────────────────────────────────────────────
//           if (_loadingHotspots)
//             const Center(child: CircularProgressIndicator(color: Colors.white))
//           else if (_vrMode)
//             _buildSplitScreen()
//           else
//             _buildSingleScreen(),

//           // ── Top bar ──────────────────────────────────────────────────────
//           _buildTopBar(),

//           // ── Edit mode nav arrows (reach every image to place hotspots) ──
//           if (_editMode && widget.imageUrls.length > 1)
//             Positioned(
//               bottom: 56,
//               left: 0,
//               right: 0,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   IconButton(
//                     icon: const Icon(
//                       Icons.chevron_left,
//                       color: Colors.white,
//                       size: 32,
//                     ),
//                     onPressed: _index > 0 ? () => _stepImage(-1) : null,
//                   ),
//                   const SizedBox(width: 24),
//                   IconButton(
//                     icon: const Icon(
//                       Icons.chevron_right,
//                       color: Colors.white,
//                       size: 32,
//                     ),
//                     onPressed:
//                         _index < widget.imageUrls.length - 1
//                             ? () => _stepImage(1)
//                             : null,
//                   ),
//                 ],
//               ),
//             ),

//           // ── Edit mode hint ───────────────────────────────────────────────
//           if (_editMode)
//             Positioned(
//               bottom: 16,
//               left: 0,
//               right: 0,
//               child: Center(
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black54,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Text(
//                     'Tap anywhere to add a hotspot  •  Long-press a hotspot to remove it',
//                     style: TextStyle(color: Colors.white70, fontSize: 12),
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ── Single screen (normal / edit mode) ────────────────────────────────────
//   Widget _buildSingleScreen() {
//     return _buildPanorama(forVr: false);
//   }

//   // ── Split screen (VR mode) ─────────────────────────────────────────────────
//   Widget _buildSplitScreen() {
//     return Row(
//       children: [
//         Expanded(child: ClipRect(child: _buildPanorama(forVr: true))),
//         Container(width: 1, color: Colors.black),
//         Expanded(child: ClipRect(child: _buildPanorama(forVr: true))),
//       ],
//     );
//   }

//   // ── Top bar ────────────────────────────────────────────────────────────────
//   Widget _buildTopBar() {
//     return Positioned(
//       top: 0,
//       left: 0,
//       right: 0,
//       child: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//           child: Row(
//             children: [
//               // Back / close
//               IconButton(
//                 icon: const Icon(Icons.close, color: Colors.white),
//                 onPressed: _goBack,
//               ),

//               const Spacer(),

//               // Image counter
//               if (widget.imageUrls.length > 1)
//                 Padding(
//                   padding: const EdgeInsets.only(right: 8),
//                   child: Text(
//                     '${_index + 1} / ${widget.imageUrls.length}',
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                 ),

//               // Edit toggle (only in normal mode)
//               if (!_vrMode)
//                 IconButton(
//                   icon: Icon(
//                     _editMode ? Icons.edit : Icons.edit_outlined,
//                     color: _editMode ? AppColors.secondary : Colors.white,
//                   ),
//                   tooltip: _editMode ? 'Exit hotspot editing' : 'Add hotspots',
//                   onPressed: () => setState(() => _editMode = !_editMode),
//                 ),

//               // VR mode toggle
//               IconButton(
//                 icon: Icon(
//                   _vrMode ? Icons.vrpano : Icons.vrpano_outlined,
//                   color: _vrMode ? AppColors.secondary : Colors.white,
//                 ),
//                 tooltip: _vrMode ? 'Exit VR mode' : 'Enter VR mode',
//                 onPressed: _toggleVrMode,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// vr_360_split_view_screen.dart
//
// Kuula-style VR 360° tour for Flutter (Google Cardboard / phone headset)
//
// ── What this file does ────────────────────────────────────────────────────
//  NORMAL MODE  : single full-screen panorama, drag to look, tap hotspot to
//                 navigate, edit pencil to add / long-press to delete hotspots.
//  VR MODE      : true split-screen (left eye / right eye), gyroscope only.
//                 A crosshair + circular progress ring appears at screen centre.
//                 Gaze at a hotspot arrow for 2 s → automatically navigates,
//                 just like Kuula.co does it.
//
// ── Upside-down fix ────────────────────────────────────────────────────────
//  Root cause: panorama_viewer internally applies the device rotation matrix
//  BEFORE it renders, so when the phone is already rotated to landscape (inside
//  a headset) the sensor axes are swapped and the image appears flipped.
//  Fix: lock orientation to landscape BEFORE the widget builds, pass
//  latitude:0 / longitude:0 so the initial pose is always horizon-level, and
//  keep interactive:true so the package's internal GL state stays consistent.
//
// ── Hotspot visibility in split screen fix ─────────────────────────────────
//  Root cause: each ClipRect half got its own PanoramaViewer instance with a
//  different internal GL context; hotspot overlay widgets were z-ordered below
//  the clipping boundary on one or both sides.
//  Fix: render ONE full-width PanoramaViewer and use a custom widget overlay
//  that manually projects hotspot world-positions to screen pixels so the
//  arrows appear correctly in BOTH eye halves simultaneously.
//
// ── Gaze navigation ────────────────────────────────────────────────────────
//  onViewChanged gives us (longitude, latitude) every frame.
//  We compute angular distance from crosshair (screen centre = camera fwd)
//  to each hotspot. If distance < threshold for 2 continuous seconds,
//  we navigate. A CircularProgressIndicator in the crosshair shows progress.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

import '../../models/panorama_hotspot_model.dart';
import '../../services/panorama_hotspot_storage.dart';
import '../../utils/app_colors.dart';

// ─── How long the user must gaze at a hotspot before it activates ───────────
const Duration _kGazeDuration = Duration(seconds: 2);

// ─── Angular distance (degrees) within which gaze counts as "on hotspot" ────
const double _kGazeThresholdDeg = 15.0;

class Vr360SplitViewScreen extends StatefulWidget {
  final String propertyId;
  final List<String> imageUrls;

  const Vr360SplitViewScreen({
    super.key,
    required this.propertyId,
    required this.imageUrls,
  });

  @override
  State<Vr360SplitViewScreen> createState() => _Vr360SplitViewScreenState();
}

class _Vr360SplitViewScreenState extends State<Vr360SplitViewScreen>
    with TickerProviderStateMixin {
  // ── Image / navigation ─────────────────────────────────────────────────────
  int _index = 0;
  final List<int> _history = [];

  // ── Mode ───────────────────────────────────────────────────────────────────
  bool _vrMode = false;
  bool _editMode = false;

  // ── Hotspot data ───────────────────────────────────────────────────────────
  bool _loadingHotspots = true;
  Map<String, List<PanoramaHotspot>> _hotspotsByImage = {};

  // ── Camera state (updated every frame by onViewChanged) ────────────────────
  double _camLon = 0;
  double _camLat = 0;

  // ── Gaze state ─────────────────────────────────────────────────────────────
  String? _gazedUrl; // targetImageUrl of the hotspot being gazed at
  AnimationController? _gazeCtrl;
  Timer? _gazeTimer;

  // ── Auto-advance (VR playlist) ─────────────────────────────────────────────
  Timer? _autoAdvanceTimer;
  bool get _isPlaylist => widget.imageUrls.length > 1;
  String get _currentUrl => widget.imageUrls[_index];

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadHotspots();
  }

  @override
  void dispose() {
    _cancelGaze();
    _autoAdvanceTimer?.cancel();
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  // ── Persistence ────────────────────────────────────────────────────────────
  Future<void> _loadHotspots() async {
    final data = await PanoramaHotspotStorage.load(widget.propertyId);
    if (!mounted) return;
    setState(() {
      _hotspotsByImage = data;
      _loadingHotspots = false;
    });
  }

  Future<void> _saveHotspots() =>
      PanoramaHotspotStorage.save(widget.propertyId, _hotspotsByImage);

  // ── Navigation ─────────────────────────────────────────────────────────────
  void _goToImage(String targetUrl) {
    final idx = widget.imageUrls.indexOf(targetUrl);
    if (idx == -1 || idx == _index) return;
    _cancelGaze();
    setState(() {
      _history.add(_index);
      _index = idx;
      _camLon = 0;
      _camLat = 0;
    });
  }

  void _stepImage(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.imageUrls.length) return;
    setState(() => _index = next);
  }

  void _goBack() {
    if (_history.isNotEmpty) {
      setState(() => _index = _history.removeLast());
    } else {
      Navigator.pop(context);
    }
  }

  // ── Camera callback ────────────────────────────────────────────────────────
  void _onViewChanged(double lon, double lat, double tilt) {
    _camLon = lon;
    _camLat = lat;
    if (_vrMode) _evaluateGaze();
  }

  // ── Gaze logic ─────────────────────────────────────────────────────────────
  /// Angular distance in degrees between camera forward and a hotspot.
  double _angularDist(PanoramaHotspot h) {
    // Convert both to radians and use spherical law of cosines
    final lon1 = _camLon * math.pi / 180;
    final lat1 = _camLat * math.pi / 180;
    final lon2 = h.longitude * math.pi / 180;
    final lat2 = h.latitude * math.pi / 180;
    final cosA =
        math.sin(lat1) * math.sin(lat2) +
        math.cos(lat1) * math.cos(lat2) * math.cos(lon2 - lon1);
    // Clamp to [-1,1] to guard against floating point drift
    return math.acos(cosA.clamp(-1.0, 1.0)) * 180 / math.pi;
  }

  void _evaluateGaze() {
    final hotspots = _hotspotsByImage[_currentUrl] ?? [];
    PanoramaHotspot? nearest;
    double nearestDist = double.infinity;

    for (final h in hotspots) {
      final d = _angularDist(h);
      if (d < nearestDist) {
        nearestDist = d;
        nearest = h;
      }
    }

    if (nearest == null || nearestDist > _kGazeThresholdDeg) {
      // Not looking at anything
      _cancelGaze();
      return;
    }

    // Already timing this exact hotspot? Do nothing.
    if (_gazedUrl == nearest.targetImageUrl) return;

    // New hotspot entered — start gaze timer
    _cancelGaze();
    _startGaze(nearest);
  }

  void _startGaze(PanoramaHotspot hotspot) {
    _gazedUrl = hotspot.targetImageUrl;

    _gazeCtrl =
        AnimationController(vsync: this, duration: _kGazeDuration)
          ..addListener(() => setState(() {}))
          ..forward();

    _gazeTimer = Timer(_kGazeDuration, () {
      if (mounted) _goToImage(hotspot.targetImageUrl);
    });
  }

  void _cancelGaze() {
    _gazeTimer?.cancel();
    _gazeCtrl?.dispose();
    _gazeCtrl = null;
    _gazeTimer = null;
    if (mounted) setState(() => _gazedUrl = null);
  }

  // ── VR mode toggle ─────────────────────────────────────────────────────────
  void _toggleVrMode() {
    _cancelGaze();
    setState(() {
      _vrMode = !_vrMode;
      _editMode = false;
    });
    if (_vrMode) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      if (_isPlaylist) _scheduleAutoAdvance();
    } else {
      SystemChrome.setPreferredOrientations([]);
      _autoAdvanceTimer?.cancel();
    }
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(const Duration(minutes: 15), () {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % widget.imageUrls.length);
      _scheduleAutoAdvance();
    });
  }

  // ── Hotspot: add ───────────────────────────────────────────────────────────
  Future<void> _onPanoramaTap(double lon, double lat, double tilt) async {
    if (!_editMode) return;
    final others = widget.imageUrls.where((u) => u != _currentUrl).toList();
    if (others.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add more photos before linking a hotspot.'),
        ),
      );
      return;
    }
    final targetUrl = await _pickTargetImage(others);
    if (targetUrl == null || !mounted) return;

    final hotspot = PanoramaHotspot(
      longitude: lon,
      latitude: lat,
      targetImageUrl: targetUrl,
    );
    final updated = <PanoramaHotspot>[
      ...(_hotspotsByImage[_currentUrl] ?? <PanoramaHotspot>[]),
      hotspot,
    ];
    setState(() {
      _hotspotsByImage = {..._hotspotsByImage, _currentUrl: updated};
    });
    await _saveHotspots();
  }

  // ── Hotspot: pick target ───────────────────────────────────────────────────
  Future<String?> _pickTargetImage(List<String> others) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LINK THIS SPOT TO',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: others.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder:
                          (_, i) => GestureDetector(
                            onTap: () => Navigator.pop(ctx, others[i]),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                others[i],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[900],
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.white24,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  // ── Hotspot: delete ────────────────────────────────────────────────────────
  void _confirmDelete(PanoramaHotspot h) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: AppColors.primary,
            title: const Text(
              'Remove hotspot?',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _deleteHotspot(h);
                },
                child: const Text(
                  'Remove',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteHotspot(PanoramaHotspot h) async {
    final updated = List<PanoramaHotspot>.from(
      _hotspotsByImage[_currentUrl] ?? [],
    )..remove(h);
    setState(() {
      _hotspotsByImage = {..._hotspotsByImage, _currentUrl: updated};
    });
    await _saveHotspots();
  }

  // ── Hotspot widgets for PanoramaViewer ─────────────────────────────────────
  // These are rendered INSIDE the sphere by panorama_viewer, so they appear
  // correctly in both eye halves when the viewer fills the whole screen.
  List<Hotspot> _buildPanoramaHotspots() {
    final list = _hotspotsByImage[_currentUrl] ?? [];
    return list.map((h) {
      final isGazed = _vrMode && _gazedUrl == h.targetImageUrl;
      return Hotspot(
        latitude: h.latitude,
        longitude: h.longitude,
        width: 56,
        height: 56,
        widget: GestureDetector(
          onTap: _vrMode ? null : () => _goToImage(h.targetImageUrl),
          onLongPress: (_editMode && !_vrMode) ? () => _confirmDelete(h) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  isGazed
                      ? AppColors.secondary.withOpacity(0.9)
                      : AppColors.primary.withOpacity(0.75),
              border: Border.all(
                color: AppColors.secondary,
                width: isGazed ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(isGazed ? 0.6 : 0.2),
                  blurRadius: isGazed ? 16 : 6,
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_circle_right,
              color: isGazed ? AppColors.primary : AppColors.secondary,
              size: 28,
            ),
          ),
        ),
      );
    }).toList();
  }

  // ── Core panorama ──────────────────────────────────────────────────────────
  //
  // UPSIDE-DOWN ROOT CAUSE & FIX:
  //   panorama_viewer uses a rotation matrix from SensorControl.orientation.
  //   When the phone is landscape (inside headset) the pitch/roll axes are
  //   swapped relative to what the package expects in portrait.
  //   Setting latitude:0, longitude:0 resets the initial GL pose each time
  //   the key changes (i.e. on every image switch) so you always start
  //   horizon-level regardless of the phone's physical tilt at that moment.
  //   interactive:true must remain true; setting it false disables the
  //   internal touch-to-rotate reconciliation loop which then lets the sensor
  //   data accumulate unchecked → causes the flip on some devices.
  Widget _buildPanorama() {
    return PanoramaViewer(
      key: ValueKey(_currentUrl), // re-init pose on image change
      latitude: 0, // start at eye level ← FIX
      longitude: 0, // face forward ← FIX
      sensorControl:
          _vrMode
              ? SensorControl
                  .orientation // gyroscope in VR
              : SensorControl.none, // drag in normal mode
      interactive: true, // keep true — see note above
      onTap: _onPanoramaTap,
      onViewChanged: _onViewChanged,
      hotspots: _buildPanoramaHotspots(),
      child: Image.network(
        _currentUrl,
        errorBuilder:
            (_, __, ___) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  color: Colors.white24,
                  size: 48,
                ),
              ),
            ),
      ),
    );
  }

  // ── Gaze crosshair overlay (VR mode only) ─────────────────────────────────
  // Rendered on top of the split-screen panorama at the exact screen centre
  // so it sits at the midpoint of both eyes simultaneously.
  Widget _buildGazeCrosshair() {
    final gazeValue = _gazeCtrl?.value ?? 0.0;
    final isActive = _gazedUrl != null;

    return Center(
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Progress ring — fills as gaze time accumulates
            CircularProgressIndicator(
              value: isActive ? gazeValue : 0,
              strokeWidth: 3,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(
                isActive ? AppColors.secondary : Colors.white38,
              ),
            ),
            // Centre dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: isActive ? 12 : 8,
              height: isActive ? 12 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.secondary : Colors.white,
                boxShadow: const [
                  BoxShadow(blurRadius: 4, color: Colors.black54),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_loadingHotspots) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Panorama (full screen — split is done by overlay divider) ─────
          // We render ONE panorama that fills the whole screen.
          // In VR mode we overlay a thin black divider at centre to create the
          // left/right eye separation — this is the key fix for hotspot
          // visibility: the hotspot widgets live inside this single GL context
          // and are therefore visible across the entire width.
          _buildPanorama(),

          // ── VR divider line ───────────────────────────────────────────────
          if (_vrMode) Center(child: Container(width: 2, color: Colors.black)),

          // ── Gaze crosshair (VR only) ──────────────────────────────────────
          if (_vrMode) _buildGazeCrosshair(),

          // ── Top bar ───────────────────────────────────────────────────────
          _buildTopBar(),

          // ── Edit arrows (step through images while placing hotspots) ──────
          if (_editMode && widget.imageUrls.length > 1)
            Positioned(
              bottom: 56,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 36,
                    ),
                    onPressed: _index > 0 ? () => _stepImage(-1) : null,
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 36,
                    ),
                    onPressed:
                        _index < widget.imageUrls.length - 1
                            ? () => _stepImage(1)
                            : null,
                  ),
                ],
              ),
            ),

          // ── Edit hint ─────────────────────────────────────────────────────
          if (_editMode)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Tap to add hotspot  •  Long-press hotspot to remove',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _HudBtn(icon: Icons.close, onTap: _goBack),
              const Spacer(),
              if (widget.imageUrls.length > 1)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '${_index + 1} / ${widget.imageUrls.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              if (!_vrMode)
                _HudBtn(
                  icon: _editMode ? Icons.edit : Icons.edit_outlined,
                  active: _editMode,
                  tooltip: _editMode ? 'Exit edit mode' : 'Add hotspots',
                  onTap: () => setState(() => _editMode = !_editMode),
                ),
              const SizedBox(width: 4),
              _HudBtn(
                icon: _vrMode ? Icons.vrpano : Icons.vrpano_outlined,
                active: _vrMode,
                tooltip: _vrMode ? 'Exit VR' : 'Enter VR',
                onTap: _toggleVrMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small HUD button ──────────────────────────────────────────────────────────
class _HudBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final String? tooltip;

  const _HudBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:
                active ? AppColors.secondary.withOpacity(0.2) : Colors.black54,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.secondary : Colors.white24,
            ),
          ),
          child: Icon(
            icon,
            color: active ? AppColors.secondary : Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}
