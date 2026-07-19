import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/media_model.dart';
import '../models/property_model.dart';
import '../providers/user_provider.dart';
import '../services/media_service.dart';
import '../utils/app_colors.dart';
import '../widgets/initials_avatar.dart';
import '../widgets/property_media_tiles.dart';

/// Full property detail page, opened when a property card is tapped.
/// Replaces the old media-options bottom sheet — the same three "view
/// property" options now live inline in this page instead of a modal.
class PropertyDetailScreen extends StatelessWidget {
  final PropertyModel property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final token =
        context.watch<UserProvider>().userData?['accessToken'] as String?;
    final displayName = _displayName(context);
    final propertyId = property.id.toString();

    return Scaffold(
      backgroundColor: AppColors.black,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          child:
              token == null
                  ? const Center(
                    child: Text(
                      "Not signed in",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                  : FutureBuilder<List<List<MediaModel>>>(
                    future: Future.wait([
                      MediaService.getImages(token, propertyId),
                      MediaService.getMedia(
                        token,
                        propertyId,
                        mediaType: "VIDEO",
                      ),
                      MediaService.getMedia(
                        token,
                        propertyId,
                        mediaType: "VR360",
                      ),
                    ]),
                    builder: (context, snapshot) {
                      final loading =
                          snapshot.connectionState != ConnectionState.done;
                      final images =
                          loading ? <MediaModel>[] : snapshot.data![0];
                      final videos =
                          loading ? <MediaModel>[] : snapshot.data![1];
                      final vr360 =
                          loading ? <MediaModel>[] : snapshot.data![2];

                      if (loading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        );
                      }

                      final heroUrl =
                          images.isNotEmpty
                              ? images.first.url
                              : property.thumbnailUrl;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(context, displayName),
                            const SizedBox(height: 12),
                            if (heroUrl != null)
                              _buildHeroImage(heroUrl)
                            else
                              _buildNoImageHeader(),
                            _buildPriceSection(),
                            _buildFeatureGrid(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "VIEW PROPERTY",
                                    style: TextStyle(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  PropertyMediaTiles(
                                    propertyId: propertyId,
                                    images: images,
                                    videos: videos,
                                    vr360: vr360,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
        ),
      ),
    );
  }

  String _displayName(BuildContext context) {
    final userData = context.watch<UserProvider>().userData;
    return userData != null
        ? '${userData['firstname'] ?? ''} ${userData['lastname'] ?? ''}'.trim()
        : "Guest";
  }

  Widget _buildHeader(BuildContext context, String displayName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          const Text(
            "GHAR360",
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          InitialsAvatar(displayName: displayName),
        ],
      ),
    );
  }

  Widget _buildHeroImage(String heroUrl) {
    return Stack(
      children: [
        SizedBox(
          height: 300,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: heroUrl,
            fit: BoxFit.cover,
            placeholder:
                (context, url) => const Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
            errorWidget:
                (context, url, error) => const Center(
                  child: Icon(Icons.image, color: Colors.white24, size: 50),
                ),
          ),
        ),
        Positioned(top: 14, left: 24, child: _exclusiveBadge()),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.ownerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.secondary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "${property.locality}, ${property.address}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoImageHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _exclusiveBadge(),
          const SizedBox(height: 12),
          Text(
            property.ownerName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.secondary,
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  "${property.locality}, ${property.address}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exclusiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        "EXCLUSIVE LISTING",
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildPriceSection() {
    final isRent = property.type == "RENT";
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRent ? "RENTAL PRICE" : "SALE PRICE",
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "₹${property.price}",
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isRent) ...[
                const SizedBox(width: 6),
                const Text(
                  "/mo",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _featureCard(
                  Icons.bed_outlined,
                  "${property.displayBedrooms} Bedrooms",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _featureCard(
                  Icons.bathtub_outlined,
                  "${property.displayBathrooms} Bathrooms",
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _featureCard(
                  Icons.straighten,
                  "${property.displaySquareFeet} sq.ft",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _featureCard(
                  Icons.local_parking_outlined,
                  "${property.displayParking} Parking",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featureCard(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
