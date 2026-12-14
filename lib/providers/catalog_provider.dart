import 'package:flutter/foundation.dart';
import '../models/destination_model.dart';
import '../models/tour_model.dart';
import '../services/api_service.dart';

class CatalogProvider extends ChangeNotifier {
  final ApiService api;

  List<DestinationModel> _destinations = [];
  List<TourModel> _tours = [];
  String _destinationQuery = '';
  final Set<String> _selectedInterests = {};
  String _tourQuery = '';
  bool _hasPreferences = false;
  bool _loadingDestinations = false;
  bool _loadingTours = false;
  String? _error;

  CatalogProvider(this.api);

  List<DestinationModel> get destinations => _destinations;
  List<TourModel> get tours => _tours;
  String get destinationQuery => _destinationQuery;
  Set<String> get selectedInterests => Set.unmodifiable(_selectedInterests);
  String get tourQuery => _tourQuery;
  bool get hasPreferences => _hasPreferences;
  bool get loadingDestinations => _loadingDestinations;
  bool get loadingTours => _loadingTours;
  String? get error => _error;

  void toggleInterest(String interest) {
    if (_selectedInterests.contains(interest)) {
      _selectedInterests.remove(interest);
    } else {
      _selectedInterests.add(interest);
    }
    notifyListeners();
  }

  void clearFilters() {
    _destinationQuery = '';
    _selectedInterests.clear();
    notifyListeners();
  }

  Future<void> fetchDestinations({String? query}) async {
    if (query != null) {
      _destinationQuery = query.trim();
    }
    _loadingDestinations = true;
    _error = null;
    notifyListeners();

    try {
      final qp = <String, dynamic>{};
      if (_destinationQuery.isNotEmpty) {
        qp['q'] = _destinationQuery;
      }
      if (_selectedInterests.isNotEmpty) {
        qp['interests[]'] = _selectedInterests.toList();
      }

      final res = await api.getJson('/destinations', queryParameters: qp);
      _hasPreferences = res['has_preferences'] == true;
      final list = res['data'] as List<dynamic>? ?? [];
      _destinations = list
          .whereType<Map>()
          .map((e) => DestinationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loadingDestinations = false;
      notifyListeners();
    }
  }

  Future<DestinationModel> fetchDestinationDetail(int id) async {
    final res = await api.getJson('/destinations/$id');
    return DestinationModel.fromJson(
      Map<String, dynamic>.from(res['data'] as Map),
    );
  }

  Future<void> fetchTours({String? query}) async {
    if (query != null) {
      _tourQuery = query.trim();
    }
    _loadingTours = true;
    _error = null;
    notifyListeners();

    try {
      final qp = <String, dynamic>{};
      if (_tourQuery.isNotEmpty) {
        qp['q'] = _tourQuery;
      }
      final res = await api.getJson('/tours', queryParameters: qp);
      final list = res['data'] as List<dynamic>? ?? [];
      _tours = list
          .whereType<Map>()
          .map((e) => TourModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loadingTours = false;
      notifyListeners();
    }
  }

  Future<TourModel> fetchTourDetail(int id) async {
    final res = await api.getJson('/tours/$id');
    return TourModel.fromJson(
      Map<String, dynamic>.from(res['data'] as Map),
    );
  }
}
