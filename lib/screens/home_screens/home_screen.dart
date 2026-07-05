import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ghar_360_app/properties_screens/properties_screen.dart';
import 'package:ghar_360_app/providers/property_provider.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../../models/property_model.dart';
import '../../providers/user_provider.dart';
import '../../widgets/property_media_options_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _carouselController;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController(viewportFraction: 0.82);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<UserProvider>().userData?['accessToken'];
      if (token != null) {
        context.read<PropertyProvider>().fetchProperties(token);
      }
    });
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  void _scrollCarousel(int direction) {
    if (!_carouselController.hasClients) return;
    if (direction > 0) {
      _carouselController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _carouselController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _openAllProperties() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PropertiesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userData = userProvider.userData;
    final propertyProvider = context.watch<PropertyProvider>();
    final recentList = propertyProvider.recentProperties();
    final displayName =
        userData != null
            ? '${userData['firstname'] ?? ''} ${userData['lastname'] ?? ''}'
                .trim()
            : "Guest";

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: AppColors.black,
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TOP HEADER ---
                    Row(
                      children: [
                        Image.asset(
                          "assets/images/logos/png/app-logo-1.png",
                          width: 26,
                          height: 26,
                          errorBuilder:
                              (context, error, stackTrace) => const Icon(
                                Icons.home_rounded,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                        ),
                        const SizedBox(width: 8),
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
                        _buildAvatar(displayName),
                      ],
                    ),

                    const SizedBox(height: 28),
                    const Text(
                      "DASHBOARD OVERVIEW",
                      style: TextStyle(
                        color: AppColors.secondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                        children: [
                          const TextSpan(
                            text: "Welcome back, ",
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                          TextSpan(
                            text: displayName,
                            style: const TextStyle(color: AppColors.secondary),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // --- PROPERTY PORTFOLIO ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle("Property Portfolio"),
                        _viewAllLink(_openAllProperties),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: "FOR SALE",
                            count: "${propertyProvider.saleProperties.length}",
                            icon: Icons.sell_outlined,
                            isGold: true,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildStatCard(
                            title: "FOR RENT",
                            count: "${propertyProvider.rentProperties.length}",
                            icon: Icons.key_outlined,
                            isGold: false,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // --- RECENT PROPERTIES ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle("Recent Properties"),
                        Row(
                          children: [
                            _carouselNavButton(
                              icon: Icons.chevron_left,
                              onTap: () => _scrollCarousel(-1),
                            ),
                            const SizedBox(width: 8),
                            _carouselNavButton(
                              icon: Icons.chevron_right,
                              onTap: () => _scrollCarousel(1),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    if (propertyProvider.isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        ),
                      )
                    else if (recentList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          "No properties found",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      SizedBox(
                        height: 300,
                        child: PageView.builder(
                          controller: _carouselController,
                          padEnds: false,
                          itemCount: recentList.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: _buildPropertyCard(
                                property: recentList[index],
                                isNewListing: index == 0,
                              ),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 32),

                    // --- RECENT ACTIVITY ---
                    _buildSectionTitle("Recent Activity"),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.secondary.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          _activityTile(
                            icon: Icons.person_add_alt_1,
                            title: "New Lead",
                            subtitle: "Someone showed interest in a listing",
                            time: "2m ago",
                          ),
                          _divider(),
                          _activityTile(
                            icon: Icons.description_outlined,
                            title: "Contract Updated",
                            subtitle: "A draft contract was revised",
                            time: "1h ago",
                          ),
                          _divider(),
                          _activityTile(
                            icon: Icons.payments_outlined,
                            title: "Rent Received",
                            subtitle: "Payment recorded for a property",
                            time: "4h ago",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // --- FLOATING ADD BUTTON ---
              // Positioned(
              //   bottom: 24,
              //   right: 24,
              //   child: GestureDetector(
              //     onTap: () {
              //       ScaffoldMessenger.of(context).showSnackBar(
              //         const SnackBar(
              //           content: Text("Add property — coming soon"),
              //         ),
              //       );
              //     },
              //     child: Container(
              //       width: 56,
              //       height: 56,
              //       decoration: BoxDecoration(
              //         gradient: AppGradients.goldGradient,
              //         shape: BoxShape.circle,
              //         boxShadow: [
              //           BoxShadow(
              //             color: Colors.black.withOpacity(0.4),
              //             blurRadius: 12,
              //             offset: const Offset(0, 6),
              //           ),
              //         ],
              //       ),
              //       child: const Icon(
              //         Icons.add,
              //         color: AppColors.primary,
              //         size: 28,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String displayName) {
    final parts =
        displayName
            .trim()
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .toList();
    final initials =
        parts.isEmpty
            ? "?"
            : (parts.length == 1
                    ? parts[0][0]
                    : "${parts.first[0]}${parts.last[0]}")
                .toUpperCase();

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.goldGradient,
        border: Border.all(color: AppColors.secondary, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _viewAllLink(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: const Text(
        "VIEW ALL",
        style: TextStyle(
          color: AppColors.secondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _carouselNavButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
        ),
        child: Icon(icon, color: AppColors.secondary, size: 18),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required bool isGold,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isGold ? AppGradients.goldGradient : null,
        color: isGold ? null : AppColors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.25),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: isGold ? AppColors.primary : AppColors.secondary,
            size: 26,
          ),
          const SizedBox(height: 18),
          Text(
            count,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: isGold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color:
                  isGold
                      ? AppColors.primary.withOpacity(0.7)
                      : AppColors.secondary.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard({
    required PropertyModel property,
    required bool isNewListing,
  }) {
    return GestureDetector(
      onTap: () => showPropertyMediaOptions(context, property),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.secondary.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Container(
                    height: 190,
                    width: double.infinity,
                    color: AppColors.primary,
                    child:
                        property.thumbnailUrl != null
                            ? CachedNetworkImage(
                              imageUrl: property.thumbnailUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 190,
                              placeholder:
                                  (context, url) => const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.secondary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                              errorWidget:
                                  (context, url, error) => const Icon(
                                    Icons.image,
                                    color: Colors.white24,
                                    size: 44,
                                  ),
                            )
                            : const Icon(
                              Icons.image,
                              color: Colors.white24,
                              size: 44,
                            ),
                  ),
                ),
                if (isNewListing)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        "NEW LISTING",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                Positioned(top: 10, right: 10, child: const _FavoriteButton()),
                Positioned(
                  bottom: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      property.type,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.ownerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${property.locality}, ${property.address}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "₹ ${property.price}",
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withOpacity(0.12),
            ),
            child: Icon(icon, color: AppColors.secondary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: TextStyle(
              color: AppColors.textSecondary.withOpacity(0.6),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
    height: 1,
    color: AppColors.secondary.withOpacity(0.06),
    indent: 16,
    endIndent: 16,
  );
}

/// Local, non-persisted "save" toggle — there is no favorites/saved
/// properties API yet, so this only reflects UI state for this session.
class _FavoriteButton extends StatefulWidget {
  const _FavoriteButton();

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _saved = !_saved),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black45,
        ),
        child: Icon(
          _saved ? Icons.favorite : Icons.favorite_border,
          color: _saved ? AppColors.secondary : Colors.white,
          size: 16,
        ),
      ),
    );
  }
}
