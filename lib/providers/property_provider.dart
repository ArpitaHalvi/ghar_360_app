import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';

class PropertyProvider with ChangeNotifier {
  List<PropertyModel> _properties = [];
  bool _isLoading = false;

  List<PropertyModel> get properties => _properties;
  bool get isLoading => _isLoading;

  // Filter lists for the TabBar
  List<PropertyModel> get saleProperties => _properties.where((p) => p.type == "SALE").toList();
  List<PropertyModel> get rentProperties => _properties.where((p) => p.type == "RENT").toList();

  Future<void> fetchProperties(
    String token, {
    String city = "",
    String state = "",
    double? minPrice,
    double? maxPrice,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final List<PropertyModel>? fetchedData = await PropertyService.getDealerProperties(
        token,
        city: city,
        state: state,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (fetchedData != null) {
        _properties = fetchedData;
      }
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}