import 'package:flutter/material.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';

import '../models/property_model.dart';
import '../providers/property_provider.dart';
import '../providers/user_provider.dart';

// 1. Enum to manage different filter categories
enum FilterType { price, location, owner, propertyType }

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Fetch properties after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = Provider.of<UserProvider>(context, listen: false).userData?['accessToken'];
      if (token != null) {
        Provider.of<PropertyProvider>(context, listen: false).fetchProperties(token);
      }
    });
  }

  // Example state variables for filters
  double _maxPrice = 500000;
  String _selectedCity = "Bhopal";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text("PROPERTIES",
            style: TextStyle(color: AppColors.secondary, letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.secondary,
          indicatorWeight: 3,
          labelColor: AppColors.secondary,
          unselectedLabelColor: AppColors.textSecondary.withOpacity(0.5),
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
          tabs: const [
            Tab(text: "FOR SALE"),
            Tab(text: "FOR RENT"),
          ],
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
        border: Border(bottom: BorderSide(color: AppColors.secondary.withOpacity(0.1))),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            _filterChip("Price Range", Icons.payments_outlined, FilterType.price),
            _filterChip("Location", Icons.location_on_outlined, FilterType.location),
            _filterChip("Owner", Icons.person_search_outlined, FilterType.owner),
            _filterChip("Property Type", Icons.home_work_outlined, FilterType.propertyType),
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
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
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
                left: 24, right: 24, top: 24,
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
                        style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      )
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
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: const Text("APPLY FILTER",
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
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
      case FilterType.price: return "PRICE RANGE";
      case FilterType.location: return "LOCATION";
      case FilterType.owner: return "PROPERTY OWNER";
      case FilterType.propertyType: return "PROPERTY TYPE";
    }
  }

  Widget _buildModalContent(FilterType type, StateSetter setModalState) {
    switch (type) {
      case FilterType.price:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Max Budget: ₹${_maxPrice.toInt()}",
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            Slider(
              value: _maxPrice, min: 10000, max: 5000000,
              activeColor: AppColors.secondary,
              inactiveColor: AppColors.surface,
              onChanged: (val) => setModalState(() => _maxPrice = val),
            ),
          ],
        );
      case FilterType.location:
        return Column(
          children: ["Bhopal", "Indore", "Mumbai", "Delhi"].map((city) => ListTile(
            leading: const Icon(Icons.location_city, color: AppColors.secondary),
            title: Text(city, style: const TextStyle(color: AppColors.textPrimary)),
            onTap: () => setModalState(() => _selectedCity = city),
            trailing: _selectedCity == city ? const Icon(Icons.check_circle, color: AppColors.secondary) : null,
          )).toList(),
        );
      default:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: Text("Coming Soon...", style: TextStyle(color: AppColors.textSecondary))),
        );
    }
  }

  Widget _buildPropertyList({required String type}) {
    final propertyProvider = context.watch<PropertyProvider>();

    if (propertyProvider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
    }

    final list = type == "SALE" ? propertyProvider.saleProperties : propertyProvider.rentProperties;

    if (list.isEmpty) {
      return const Center(child: Text("No properties found", style: TextStyle(color: Colors.white)));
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
    return Container(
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
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: const Center(child: Icon(Icons.image, color: Colors.white10, size: 40)),
          ),
          ListTile(
            title: Text(property.ownerName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text("${property.locality}, ${property.address}", style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            trailing: Text("₹ ${property.price}", style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}