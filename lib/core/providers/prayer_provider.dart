import 'package:flutter/foundation.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/services/location_service.dart';

/// Resolves user location via [LocationService] (Drift-backed).
class PrayerProvider extends ChangeNotifier {
  String _currentCity = '';
  String _currentCountry = '';
  bool _isLoading = false;
  bool _hasError = false;

  LocationService get _location => getIt<LocationService>();

  String get currentCity => _currentCity;
  String get currentCountry => _currentCountry;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  Future<void> initialize({bool requestPermission = false}) async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      final loc = await _location.getLocation(
        requestPermission: requestPermission,
      );
      _currentCity = loc['city'] ?? '';
      _currentCountry = loc['country'] ?? '';
      _hasError = _currentCity.isEmpty;
    } catch (e) {
      debugPrint('PrayerProvider initialize error: $e');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshWithLocation(String city, String country) async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      await _location.saveManualLocation(city, country);
      _currentCity = city.trim();
      _currentCountry = country.trim();
      _hasError = _currentCity.isEmpty;
    } catch (e) {
      debugPrint('PrayerProvider refreshWithLocation error: $e');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshWithAutoLocation() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      await _location.clearManualOverride();
      await initialize(requestPermission: true);
    } catch (e) {
      debugPrint('PrayerProvider refreshWithAutoLocation error: $e');
      _hasError = true;
      _isLoading = false;
      notifyListeners();
    }
  }
}
