import 'package:flutter/material.dart';

import '../models/media_model.dart';
import '../screens/media_screens/image_carousel_screen.dart';
import '../screens/media_screens/property_video_screen.dart';
import '../screens/media_screens/vr360_split_view_screen.dart';
import '../utils/app_colors.dart';

/// The three "view this property" options — plain photo gallery, normal
/// video, and the VR-headset split-screen 360° photo view — depending on
/// what media is available. Presentational only; the caller (currently
/// PropertyDetailScreen) fetches the media lists and passes them in, so
/// the same fetch also backs the hero image without a duplicate network
/// call.
class PropertyMediaTiles extends StatelessWidget {
  final String propertyId;
  final List<MediaModel> images;
  final List<MediaModel> videos;
  final List<MediaModel> vr360;

  const PropertyMediaTiles({
    super.key,
    required this.propertyId,
    required this.images,
    required this.videos,
    required this.vr360,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _mediaOptionTile(
          icon: Icons.photo_library_outlined,
          title: "Photo Gallery",
          subtitle:
              images.isNotEmpty
                  ? "${images.length} photo(s) available"
                  : "No photos available",
          enabled: images.isNotEmpty,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => ImageCarouselScreen(
                      imageUrls: images.map((m) => m.url).toList(),
                    ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _mediaOptionTile(
          icon: Icons.play_circle_outline,
          title: "Watch Video",
          subtitle:
              videos.isNotEmpty
                  ? "${videos.length} video(s) available"
                  : "No video available",
          enabled: videos.isNotEmpty,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => PropertyVideoScreen(
                      videoUrls: videos.map((m) => m.url).toList(),
                    ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _mediaOptionTile(
          icon: Icons.vrpano_outlined,
          title: "VR Headset View",
          subtitle:
              vr360.isNotEmpty
                  ? "${vr360.length} VR 360 photo(s) available"
                  : "No VR 360 photos available",
          enabled: vr360.isNotEmpty,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                    builder:
                    (_) => Vr360SplitViewScreen(
                      propertyId: propertyId,
                      imageUrls: vr360.map((m) => m.url).toList(),
                    ),
              ),
            );
          },
        ),
        if (images.isEmpty && videos.isEmpty && vr360.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Text(
                "No media available for this property",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
      ],
    );
  }

  Widget _mediaOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.secondary, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (enabled)
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
