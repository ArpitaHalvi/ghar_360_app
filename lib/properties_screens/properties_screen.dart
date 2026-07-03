import 'package:flutter/material.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../models/media_model.dart';
import '../models/property_model.dart';
import '../providers/property_provider.dart';
import '../providers/user_provider.dart';
import '../services/location_service.dart';
import '../services/media_service.dart';
import '../screens/media_screens/panorama_360_view_screen.dart';
import '../screens/media_screens/vr_headset_view_screen.dart';

// 1. Enum to manage different filter categories
// Property type is not a separate filter since SALE/RENT is already
// selected via the tabs above the filter bar.
enum FilterType { price, location, owner }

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
    print("Loaded states: $states");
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

  void _clearFilters() {
    setState(() {
      _priceRange = const RangeValues(10000, 5000000);
      _selectedStateCode = null;
      _selectedCityCode = null;
      _cities = {};
    });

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          "PROPERTIES",
          style: TextStyle(
            color: AppColors.secondary,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.secondary,
          indicatorWeight: 3,
          labelColor: AppColors.secondary,
          unselectedLabelColor: AppColors.textSecondary.withOpacity(0.5),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
          tabs: const [Tab(text: "FOR SALE"), Tab(text: "FOR RENT")],
        ),
      ),
      body: Column(
        children: [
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
    );
  }

  // --- 2. DYNAMIC FILTER BAR ---
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.primary,
        border: Border(
          bottom: BorderSide(color: AppColors.secondary.withOpacity(0.1)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            _filterChip(
              "Price Range",
              Icons.payments_outlined,
              FilterType.price,
            ),
            _filterChip(
              "Location",
              Icons.location_on_outlined,
              FilterType.location,
            ),
            _filterChip(
              "Owner",
              Icons.person_search_outlined,
              FilterType.owner,
            ),
            if (_hasActiveFilters) _clearFilterChip(),
          ],
        ),
      ),
    );
  }

  Widget _clearFilterChip() {
    return GestureDetector(
      onTap: _clearFilters,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
        ),
        child: const Row(
          children: [
            Icon(Icons.filter_alt_off_outlined, color: Colors.redAccent, size: 16),
            SizedBox(width: 8),
            Text(
              "Clear Filter",
              style: TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, IconData icon, FilterType type) {
    return GestureDetector(
      onTap: () => _openGenericFilterModal(context, type),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.secondary, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            // const Icon(Icons.arrow_drop_down, color: AppColors.secondary, size: 16),
          ],
        ),
      ),
    );
  }

  // --- 3. GENERIC MODAL ENGINE ---
  void _openGenericFilterModal(BuildContext context, FilterType type) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primary,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                      Text(
                        _getModalTitle(type),
                        style: const TextStyle(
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
                  const SizedBox(height: 20),

                  // Load specific content based on chip clicked
                  _buildModalContent(type, setModalState),

                  const SizedBox(height: 30),

                  Container(
                    width: double.infinity,
                    height: 50,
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
                      ),
                      child: const Text(
                        "APPLY FILTER",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getModalTitle(FilterType type) {
    switch (type) {
      case FilterType.price:
        return "PRICE RANGE";
      case FilterType.location:
        return "LOCATION";
      case FilterType.owner:
        return "PROPERTY OWNER";
    }
  }

  Widget _buildModalContent(FilterType type, StateSetter setModalState) {
    switch (type) {
      case FilterType.price:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "₹${_priceRange.start.toInt()} - ₹${_priceRange.end.toInt()}",
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            RangeSlider(
              values: _priceRange,
              min: 10000,
              max: 5000000,
              divisions: 100,
              activeColor: AppColors.secondary,
              inactiveColor: AppColors.surface,
              labels: RangeLabels(
                "₹${_priceRange.start.toInt()}",
                "₹${_priceRange.end.toInt()}",
              ),
              onChanged: (val) => setModalState(() => _priceRange = val),
            ),
          ],
        );
      case FilterType.location:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "State",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (_states.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    _states.entries.map((entry) {
                      final isSelected = _selectedStateCode == entry.key;
                      return ChoiceChip(
                        label: Text(entry.value),
                        selected: isSelected,
                        selectedColor: AppColors.secondary,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          color:
                              isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                        ),
                        onSelected:
                            (_) => _onStateSelected(entry.key, setModalState),
                      );
                    }).toList(),
              ),
            if (_selectedStateCode != null) ...[
              const SizedBox(height: 20),
              const Text(
                "City",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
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
                        final isSelected = _selectedCityCode == entry.key;
                        return ChoiceChip(
                          label: Text(entry.value),
                          selected: isSelected,
                          selectedColor: AppColors.secondary,
                          backgroundColor: AppColors.surface,
                          labelStyle: TextStyle(
                            color:
                                isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                          ),
                          onSelected:
                              (_) => setModalState(
                                () => _selectedCityCode = entry.key,
                              ),
                        );
                      }).toList(),
                ),
            ],
          ],
        );
      default:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text(
              "Coming Soon...",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        );
    }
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

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final property = list[index];
        return _buildPropertyCard(property: property);
      },
    );
  }

  // Update Card to use the Model and dot operator
  Widget _buildPropertyCard({required PropertyModel property}) {
    return GestureDetector(
      onTap: () => _showMediaOptions(context, property),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.secondary.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
              ),
              child: const Center(
                child: Icon(Icons.image, color: Colors.white10, size: 40),
              ),
            ),
            ListTile(
              title: Text(
                property.ownerName,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                "${property.locality}, ${property.address}",
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: Text(
                "₹ ${property.price}",
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MEDIA OPTIONS (shown when a property is tapped) ---
  void _showMediaOptions(BuildContext context, PropertyModel property) {
    final token =
        Provider.of<UserProvider>(
          context,
          listen: false,
        ).userData?['accessToken'];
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
          ]),
          builder: (context, snapshot) {
            final loading =
                snapshot.connectionState != ConnectionState.done;
            final images = loading ? <MediaModel>[] : snapshot.data![0];
            final videos = loading ? <MediaModel>[] : snapshot.data![1];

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
                      icon: Icons.threesixty,
                      title: "360° Photo View",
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
                                (_) => Panorama360ViewScreen(
                                  imageUrls:
                                      images.map((m) => m.url).toList(),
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
                          videos.isNotEmpty
                              ? "Video tour available"
                              : "No video available",
                      enabled: videos.isNotEmpty,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => VRHeadsetViewScreen(
                                  videoUrl: videos.first.url,
                                ),
                          ),
                        );
                      },
                    ),
                    if (images.isEmpty && videos.isEmpty)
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
}
