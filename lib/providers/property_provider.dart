import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../services/property_service.dart';

class PropertyProvider with ChangeNotifier {
  static const int _pageSize = 10;

  List<PropertyModel> _properties = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 0;

  // Filters used by the current listing, kept so "load more" can request
  // further pages with the same filters applied.
  String _lastCity = "";
  String _lastState = "";
  double? _lastMinPrice;
  double? _lastMaxPrice;

  List<PropertyModel> get properties => _properties;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  // Filter lists for the TabBar
  List<PropertyModel> get saleProperties => _properties.where((p) => p.type == "SALE").toList();
  List<PropertyModel> get rentProperties => _properties.where((p) => p.type == "RENT").toList();

  // Most recently added properties (highest id first), for the home screen.
  List<PropertyModel> recentProperties({int count = 3}) {
    final sorted = List<PropertyModel>.from(_properties)
      ..sort((a, b) => b.id.compareTo(a.id));
    return sorted.take(count).toList();
  }

  Future<void> fetchProperties(
    String token, {
    String city = "",
    String state = "",
    double? minPrice,
    double? maxPrice,
  }) async {
    _isLoading = true;
    _currentPage = 0;
    _hasMore = true;
    _lastCity = city;
    _lastState = state;
    _lastMinPrice = minPrice;
    _lastMaxPrice = maxPrice;
    notifyListeners();

    try {
      final List<PropertyModel>? fetchedData = await PropertyService.getDealerProperties(
        token,
        city: city,
        state: state,
        minPrice: minPrice,
        maxPrice: maxPrice,
        page: _currentPage,
        size: _pageSize,
      );
      if (fetchedData != null) {
        _properties = fetchedData;
        _hasMore = fetchedData.length == _pageSize;
      }
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetches the next page and appends it to the current list, using the
  // same filters as the last fetchProperties call.
  Future<void> loadMoreProperties(String token) async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final List<PropertyModel>? fetchedData = await PropertyService.getDealerProperties(
        token,
        city: _lastCity,
        state: _lastState,
        minPrice: _lastMinPrice,
        maxPrice: _lastMaxPrice,
        page: nextPage,
        size: _pageSize,
      );
      if (fetchedData != null) {
        if (fetchedData.isEmpty) {
          _hasMore = false;
        } else {
          _currentPage = nextPage;
          _properties = [..._properties, ...fetchedData];
          _hasMore = fetchedData.length == _pageSize;
        }
      }
    } catch (e) {
      debugPrint("Provider Error: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
