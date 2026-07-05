import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

import '../../models/panorama_hotspot_model.dart';
import '../../services/panorama_hotspot_storage.dart';
import '../../utils/app_colors.dart';

/// Full-screen 360 degree panorama viewer for a property's photos.
///
/// Since the backend has no concept of hotspots, dealers place them
/// themselves: enable edit mode, tap a spot on the image (e.g. a door),
/// and pick which other photo that spot should lead to. Viewers then
/// tap that spot to jump straight to the linked photo, the way arrows
/// work in a Street View-style tour.
class Panorama360ViewScreen extends StatefulWidget {
  final String propertyId;
  final List<String> imageUrls;

  const Panorama360ViewScreen({
    super.key,
    required this.propertyId,
    required this.imageUrls,
  });

  @override
  State<Panorama360ViewScreen> createState() => _Panorama360ViewScreenState();
}

class _Panorama360ViewScreenState extends State<Panorama360ViewScreen> {
  int _index = 0;
  final List<int> _history = [];
  bool _editMode = false;
  bool _loadingHotspots = true;
  Map<String, List<PanoramaHotspot>> _hotspotsByImage = {};

  String get _currentImageUrl => widget.imageUrls[_index];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadHotspots();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _loadHotspots() async {
    final data = await PanoramaHotspotStorage.load(widget.propertyId);
    if (!mounted) return;
    setState(() {
      _hotspotsByImage = data;
      _loadingHotspots = false;
    });
  }

  void _goToImage(String targetUrl) {
    final targetIndex = widget.imageUrls.indexOf(targetUrl);
    if (targetIndex == -1 || targetIndex == _index) return;
    setState(() {
      _history.add(_index);
      _index = targetIndex;
    });
  }

  void _stepImage(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.imageUrls.length) return;
    setState(() => _index = next);
  }

  void _goBack() {
    if (_history.isEmpty) {
      Navigator.pop(context);
      return;
    }
    setState(() => _index = _history.removeLast());
  }

  Future<void> _onPanoramaTap(
    double longitude,
    double latitude,
    double tilt,
  ) async {
    if (!_editMode) return;

    final otherUrls =
        widget.imageUrls.where((u) => u != _currentImageUrl).toList();
    if (otherUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Add more photos to this property before linking a hotspot.",
          ),
        ),
      );
      return;
    }

    final targetUrl = await _pickTargetImage(otherUrls);
    if (targetUrl == null || !mounted) return;

    final hotspot = PanoramaHotspot(
      longitude: longitude,
      latitude: latitude,
      targetImageUrl: targetUrl,
    );

    final updatedForImage = <PanoramaHotspot>[
      ...(_hotspotsByImage[_currentImageUrl] ?? []),
      hotspot,
    ];
    setState(() {
      _hotspotsByImage = {
        ..._hotspotsByImage,
        _currentImageUrl: updatedForImage,
      };
    });
    await PanoramaHotspotStorage.save(widget.propertyId, _hotspotsByImage);
  }

  Future<String?> _pickTargetImage(List<String> otherUrls) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "LINK THIS SPOT TO",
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
                    itemCount: otherUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final url = otherUrls[i];
                      return GestureDetector(
                        onTap: () => Navigator.pop(context, url),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            url,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => Container(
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
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteHotspot(PanoramaHotspot hotspot) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.primary,
            title: const Text(
              "Remove hotspot?",
              style: TextStyle(color: AppColors.textPrimary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _deleteHotspot(hotspot);
                },
                child: const Text(
                  "Remove",
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteHotspot(PanoramaHotspot hotspot) async {
    final updated = List<PanoramaHotspot>.from(
      _hotspotsByImage[_currentImageUrl] ?? [],
    )..remove(hotspot);
    setState(() {
      _hotspotsByImage = {..._hotspotsByImage, _currentImageUrl: updated};
    });
    await PanoramaHotspotStorage.save(widget.propertyId, _hotspotsByImage);
  }

  List<Hotspot> _buildHotspots() {
    final hotspots = _hotspotsByImage[_currentImageUrl] ?? [];
    return hotspots.map((h) {
      return Hotspot(
        latitude: h.latitude,
        longitude: h.longitude,
        width: 44,
        height: 44,
        widget: GestureDetector(
          onTap: () => _goToImage(h.targetImageUrl),
          onLongPress: _editMode ? () => _confirmDeleteHotspot(h) : null,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.7),
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            child: const Icon(
              Icons.arrow_circle_right,
              color: AppColors.secondary,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_loadingHotspots)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            PanoramaViewer(
              key: ValueKey(_currentImageUrl),
              onTap: _onPanoramaTap,
              hotspots: _buildHotspots(),
              child: Image.network(_currentImageUrl),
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
                      onPressed: _goBack,
                    ),
                    const Spacer(),
                    if (widget.imageUrls.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          "${_index + 1} / ${widget.imageUrls.length}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    IconButton(
                      icon: Icon(
                        _editMode ? Icons.edit : Icons.edit_outlined,
                        color: _editMode ? AppColors.secondary : Colors.white,
                      ),
                      tooltip:
                          _editMode ? "Exit hotspot editing" : "Add hotspots",
                      onPressed: () => setState(() => _editMode = !_editMode),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Manual paging is only exposed in edit mode, so a dealer can
          // reach every photo to place hotspots on it even before any
          // hotspot links exist yet.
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
                      size: 32,
                    ),
                    onPressed: _index > 0 ? () => _stepImage(-1) : null,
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
                            ? () => _stepImage(1)
                            : null,
                  ),
                ],
              ),
            ),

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
                    "Tap anywhere to add a hotspot • Long-press a hotspot to remove it",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
