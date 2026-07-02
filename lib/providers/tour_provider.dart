import 'package:flutter/material.dart';
import '../models/tour_model.dart';
import '../services/tour_service.dart';

enum TourStatus { idle, loading, loaded, error }

class TourProvider with ChangeNotifier {
  final TourService _service = TourService();

  TourStatus _status = TourStatus.idle;
  List<TourScene> _scenes = [];
  String? _errorMessage;
  String? _loadedPropertyId;

  TourStatus get status => _status;
  List<TourScene> get scenes => _scenes;
  String? get errorMessage => _errorMessage;

  TourScene? findScene(String id) {
    try {
      return _scenes.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadTour(String propertyId, String accessToken) async {
    // Skip if already loaded for the same property
    if (_loadedPropertyId == propertyId && _status == TourStatus.loaded) return;

    _status = TourStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _scenes = await _service.fetchTour(propertyId, accessToken);
      _loadedPropertyId = propertyId;
      _status = TourStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = TourStatus.error;
    }

    notifyListeners();
  }

  void clear() {
    _scenes = [];
    _status = TourStatus.idle;
    _errorMessage = null;
    _loadedPropertyId = null;
    notifyListeners();
  }
}
