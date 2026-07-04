import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ghar_360_app/properties_screens/properties_screen.dart';
import 'package:ghar_360_app/providers/property_provider.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../../models/property_model.dart';
import '../../providers/user_provider.dart';
import '../../widgets/property_media_options_sheet.dart';
// import 'package:google_fonts/google_fonts.dart'; // Uncomment after adding package

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<UserProvider>().userData?['accessToken'];
      if (token != null) {
        context.read<PropertyProvider>().fetchProperties(token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userData = userProvider.userData;
    final propertyProvider = context.watch<PropertyProvider>();
    return Container(
      color: AppColors.background,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // --- LOGO SECTION ---
              SizedBox(height: 50,),
              Center(
                child: Text(
                  "GHAR360",
                  style: TextStyle(
                    fontSize: 36,
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    // fontFamily: 'Cinzel', // Use GoogleFonts here
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // --- DEALER WELCOME SECTION ---
              const Text(
                "Welcome back,",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              Text(
                userData != null ? '${userData['firstname']} ${userData['lastname']}' : "Guest", // Dealer Name
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              // --- PREMIUM STATS CARDS ---
              _buildSectionTitle("Property Portfolio"),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "FOR SALE",
                      count: "${propertyProvider.saleProperties.length}",
                      icon: Icons.sell_outlined,
                      gradient: AppGradients.goldGradient,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildStatCard(
                      title: "FOR RENT",
                      count: "${propertyProvider.rentProperties.length}",
                      icon: Icons.key_outlined,
                      gradient: LinearGradient(
                        colors: [Colors.white10, Colors.white12],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              _buildSectionTitle("Recent Activity"),
              // Add your recent properties list here...
              const SizedBox(height: 35),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle("Recent Properties"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => PropertiesScreen()));
                    },
                    child: const Text("View All",
                        style: TextStyle(color: AppColors.secondary, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // --- PROPERTY LIST ---
              if (propertyProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.secondary),
                  ),
                )
              else if (propertyProvider.recentProperties().isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    "No properties found",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), // Scroll handled by SingleChildScrollView
                  itemCount: propertyProvider.recentProperties().length,
                  itemBuilder: (context, index) {
                    final property = propertyProvider.recentProperties()[index];
                    return _buildPropertyCard(property: property);
                  },
                ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.secondary,
        fontSize: 12,
        letterSpacing: 2,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Gradient gradient,
  }) {
    bool isGold = title == "FOR SALE";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isGold ? gradient : null,
        color: isGold ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.3),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: isGold ? AppColors.primary : AppColors.secondary,
            size: 28,
          ),
          const SizedBox(height: 20),
          Text(
            count,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: isGold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isGold ? AppColors.primary.withOpacity(0.7) : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard({required PropertyModel property}) {
    return GestureDetector(
      onTap: () => showPropertyMediaOptions(context, property),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    color: Colors.grey[900],
                    child:
                        property.thumbnailUrl != null
                            ? CachedNetworkImage(
                              imageUrl: property.thumbnailUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 180,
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
                                    size: 50,
                                  ),
                            )
                            : const Icon(
                              Icons.image,
                              color: Colors.white24,
                              size: 50,
                            ),
                  ),
                ),
                // Price Badge
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppGradients.goldGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "₹ ${property.price}",
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                // Type Badge (Rent/Sale)
                Positioned(
                  top: 15,
                  left: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.secondary, width: 0.5),
                    ),
                    child: Text(
                      property.type,
                      style: const TextStyle(color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),

            // Details Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.ownerName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppColors.secondary, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${property.locality}, ${property.address}",
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}