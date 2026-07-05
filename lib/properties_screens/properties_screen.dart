import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../models/property_model.dart';
import '../providers/property_provider.dart';
import '../providers/user_provider.dart';
import '../services/location_service.dart';
import '../widgets/initials_avatar.dart';
import 'property_detail_screen.dart';

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Fetch properties after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token =
          Provider.of<UserProvider>(
            context,
            listen: false,
          ).userData?['accessToken'];
      if (token != null) {
        Provider.of<PropertyProvider>(
          context,
          listen: false,
        ).fetchProperties(token);
      }
    });

    _loadStates();
  }

  // Filter state
  RangeValues _priceRange = const RangeValues(10000, 5000000);

  Map<String, String> _states = {}; // stateCode -> stateName
  Map<String, String> _cities = {}; // cityCode -> cityName
  String? _selectedStateCode;
  String? _selectedCityCode;
  bool _loadingCities = false;

  Future<void> _loadStates() async {
    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
    if (token == null) return;

    final states = await LocationService.getStates(token);
    if (mounted) {
      setState(() => _states = states);
    }
  }

  Future<void> _onStateSelected(
    String stateCode,
    StateSetter setModalState,
  ) async {
    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
    if (token == null) return;

    setModalState(() {
      _selectedStateCode = stateCode;
      _selectedCityCode = null;
      _cities = {};
      _loadingCities = true;
    });
    final cities = await LocationService.getCities(token, stateCode);
    setModalState(() {
      _cities = cities;
      _loadingCities = false;
    });
  }

  void _applyFilters() {
    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
    if (token == null) return;

    Provider.of<PropertyProvider>(context, listen: false).fetchProperties(
      token,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      state:
          _selectedStateCode != null ? (_states[_selectedStateCode] ?? "") : "",
      city: _selectedCityCode != null ? (_cities[_selectedCityCode] ?? "") : "",
    );
  }

  bool get _hasActiveFilters =>
      _priceRange.start != 10000 ||
      _priceRange.end != 5000000 ||
      _selectedStateCode != null ||
      _selectedCityCode != null;

  void _clearFilters([StateSetter? setModalState]) {
    void reset() {
      _priceRange = const RangeValues(10000, 5000000);
      _selectedStateCode = null;
      _selectedCityCode = null;
      _cities = {};
    }

    if (setModalState != null) {
      setModalState(reset);
    }
    setState(reset);

    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
    if (token == null) return;

    Provider.of<PropertyProvider>(
      context,
      listen: false,
    ).fetchProperties(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 8),
              _buildTabBar(),
              _buildFilterBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPropertyList(type: "SALE"),
                    _buildPropertyList(type: "RENT"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HEADER ---
  Widget _buildHeader() {
    final userData = context.watch<UserProvider>().userData;
    final displayName =
        userData != null
            ? '${userData['firstname'] ?? ''} ${userData['lastname'] ?? ''}'
                .trim()
            : "Guest";

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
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
          InitialsAvatar(displayName: displayName),
        ],
      ),
    );
  }

  // --- TABS ---
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppColors.secondary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: AppColors.secondary,
        unselectedLabelColor: AppColors.textSecondary.withOpacity(0.5),
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          fontSize: 13,
        ),
        tabs: const [Tab(text: "FOR SALE"), Tab(text: "FOR RENT")],
      ),
    );
  }

  // --- SINGLE FILTER SEARCH BUTTON ---
  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
      child: GestureDetector(
        onTap: _openFilterSheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                color: AppColors.secondary,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Text(
                "FILTER SEARCH",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              if (_hasActiveFilters) ...[
                const SizedBox(width: 8),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
              const Spacer(),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UNIFIED "REFINE SEARCH" BOTTOM SHEET ---
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.of(context).viewInsets.bottom +
                    MediaQuery.of(context).padding.bottom +
                    24,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Refine Search",
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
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
                    const SizedBox(height: 16),

                    // --- LOCATION ---
                    const Text(
                      "LOCATION",
                      style: TextStyle(
                        color: AppColors.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_states.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            _states.entries.map((entry) {
                              final isSelected =
                                  _selectedStateCode == entry.key;
                              return _refineChip(
                                label: entry.value,
                                selected: isSelected,
                                onTap:
                                    () => _onStateSelected(
                                      entry.key,
                                      setModalState,
                                    ),
                              );
                            }).toList(),
                      ),
                    if (_selectedStateCode != null) ...[
                      const SizedBox(height: 16),
                      if (_loadingCities)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.secondary,
                            ),
                          ),
                        )
                      else if (_cities.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            "No cities found",
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              _cities.entries.map((entry) {
                                final isSelected =
                                    _selectedCityCode == entry.key;
                                return _refineChip(
                                  label: entry.value,
                                  selected: isSelected,
                                  onTap:
                                      () => setModalState(
                                        () => _selectedCityCode = entry.key,
                                      ),
                                );
                              }).toList(),
                        ),
                    ],

                    const SizedBox(height: 26),

                    // --- PRICE RANGE ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "PRICE RANGE",
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          "₹${_priceRange.start.toInt()} - ₹${_priceRange.end.toInt()}",
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: _priceRange,
                      min: 10000,
                      max: 5000000,
                      divisions: 100,
                      activeColor: AppColors.secondary,
                      inactiveColor: Colors.white10,
                      labels: RangeLabels(
                        "₹${_priceRange.start.toInt()}",
                        "₹${_priceRange.end.toInt()}",
                      ),
                      onChanged:
                          (val) => setModalState(() => _priceRange = val),
                    ),

                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => _clearFilters(setModalState),
                        child: const Text(
                          "CLEAR ALL",
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppGradients.goldGradient,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          _applyFilters();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                        ),
                        child: const Text(
                          "APPLY FILTER",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _refineChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected
                  ? AppColors.secondary.withOpacity(0.12)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color:
                selected
                    ? AppColors.secondary
                    : AppColors.textSecondary.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(
                Icons.check_circle,
                color: AppColors.secondary,
                size: 14,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.secondary : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _maybeLoadMore() {
    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
    if (token == null) return;
    Provider.of<PropertyProvider>(
      context,
      listen: false,
    ).loadMoreProperties(token);
  }

  Widget _buildPropertyList({required String type}) {
    final propertyProvider = context.watch<PropertyProvider>();

    if (propertyProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      );
    }

    final list =
        type == "SALE"
            ? propertyProvider.saleProperties
            : propertyProvider.rentProperties;

    if (list.isEmpty) {
      return const Center(
        child: Text(
          "No properties found",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 200) {
          _maybeLoadMore();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: list.length + (propertyProvider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= list.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              ),
            );
          }
          final property = list[index];
          return _buildPropertyCard(property: property, isFirst: index == 0);
        },
      ),
    );
  }

  Widget _buildPropertyCard({
    required PropertyModel property,
    required bool isFirst,
  }) {
    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PropertyDetailScreen(property: property),
            ),
          ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.secondary.withOpacity(0.12)),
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
                    top: Radius.circular(14),
                  ),
                  child: Container(
                    height: 210,
                    width: double.infinity,
                    color: AppColors.primary,
                    child:
                        property.thumbnailUrl != null
                            ? CachedNetworkImage(
                              imageUrl: property.thumbnailUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 210,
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
                                    size: 48,
                                  ),
                            )
                            : const Icon(
                              Icons.image,
                              color: Colors.white24,
                              size: 48,
                            ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isFirst ? "NEW FEATURE" : "FOR ${property.type}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          property.ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        "₹${property.price}",
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                        size: 14,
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
                  const SizedBox(height: 14),
                  const Divider(color: Colors.white10, height: 1),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _propertyFeature(
                        Icons.bed_outlined,
                        "${property.displayBedrooms} Beds",
                      ),
                      _propertyFeature(
                        Icons.bathtub_outlined,
                        "${property.displayBathrooms} Baths",
                      ),
                      _propertyFeature(
                        Icons.straighten,
                        "${property.displayAreaSqft.toInt()} sqft",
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

  Widget _propertyFeature(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.secondary, size: 15),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
