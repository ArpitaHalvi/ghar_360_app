import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/media_model.dart';
import '../models/property_model.dart';
import '../providers/user_provider.dart';
import '../services/media_service.dart';
import '../screens/media_screens/image_carousel_screen.dart';
import '../screens/media_screens/property_video_screen.dart';
import '../screens/media_screens/vr360_split_view_screen.dart';
import '../utils/app_colors.dart';

/// Bottom sheet shown when a property is tapped, offering a plain photo
/// gallery, a normal video view, and a VR-headset split-screen 360°
/// photo view, depending on what media is available for that property.
/// Shared by the properties list and the home screen's recent properties
/// list.
void showPropertyMediaOptions(BuildContext context, PropertyModel property) {
  final token =
      Provider.of<UserProvider>(context, listen: false).userData?['accessToken'];
  if (token == null) return;

  final propertyId = property.id.toString();

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.primary,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (sheetContext) {
      return FutureBuilder<List<List<MediaModel>>>(
        future: Future.wait([
          MediaService.getImages(token, propertyId),
          MediaService.getMedia(token, propertyId, mediaType: "VIDEO"),
          MediaService.getMedia(token, propertyId, mediaType: "VR360"),
        ]),
        builder: (context, snapshot) {
          final loading = snapshot.connectionState != ConnectionState.done;
          final images = loading ? <MediaModel>[] : snapshot.data![0];
          final videos = loading ? <MediaModel>[] : snapshot.data![1];
          final vr360 = loading ? <MediaModel>[] : snapshot.data![2];

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "VIEW PROPERTY",
                      style: TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.secondary,
                      ),
                    ),
                  )
                else ...[
                  _mediaOptionTile(
                    icon: Icons.photo_library_outlined,
                    title: "Photo Gallery",
                    subtitle:
                        images.isNotEmpty
                            ? "${images.length} photo(s) available"
                            : "No photos available",
                    enabled: images.isNotEmpty,
                    onTap: () {
                      Navigator.pop(context);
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
                      Navigator.pop(context);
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
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => Vr360SplitViewScreen(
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
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      );
    },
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
