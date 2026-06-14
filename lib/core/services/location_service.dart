import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:permission_handler/permission_handler.dart';

@lazySingleton
class LocationService {
  final SettingsRepository _settingsRepository;

  LocationService(this._settingsRepository);

  /// Resolves city/country from Drift settings (manual override) or GPS.
  Future<Map<String, String>> getLocation({
    bool requestPermission = false,
  }) async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(
      (_) => _defaultLocation(),
      (settings) async {
        if (settings.locationManualOverride && settings.city.isNotEmpty) {
          return _locationMap(settings);
        }

        final gpsLocation = await _resolveGpsLocation(
          requestPermission: requestPermission,
        );
        if (gpsLocation != null) {
          await _persistLocation(
            settings,
            city: gpsLocation['city']!,
            country: gpsLocation['country']!,
            manualOverride: false,
          );
          return gpsLocation;
        }

        if (settings.city.isNotEmpty) {
          return _locationMap(settings);
        }

        return _defaultLocation();
      },
    );
  }

  Future<void> saveManualLocation(String city, String country) async {
    final settingsResult = await _settingsRepository.getSettings();
    await settingsResult.fold((_) async {}, (settings) async {
      await _persistLocation(
        settings,
        city: city.trim(),
        country: country.trim(),
        manualOverride: true,
      );
    });
  }

  Future<void> clearManualOverride() async {
    final settingsResult = await _settingsRepository.getSettings();
    await settingsResult.fold((_) async {}, (settings) async {
      if (!settings.locationManualOverride) return;
      await _settingsRepository.saveSettings(
        settings.copyWith(locationManualOverride: false),
      );
    });
  }

  Future<bool> isManualOverrideActive() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(
      (_) => false,
      (settings) => settings.locationManualOverride,
    );
  }

  Future<Map<String, String>?> _resolveGpsLocation({
    required bool requestPermission,
  }) async {
    try {
      var status = await Permission.locationWhenInUse.status;
      if (status.isDenied && requestPermission) {
        status = await Permission.locationWhenInUse.request();
      }

      if (!(status.isGranted || status.isLimited)) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 7));

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return null;

      final place = placemarks.first;
      var city = place.locality ??
          place.subAdministrativeArea ??
          place.administrativeArea ??
          '';
      final country = place.country ?? '';

      if (city.isEmpty && place.name != null) {
        city = place.name!;
      }
      if (city.isEmpty) return null;

      return {'city': city, 'country': country};
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistLocation(
    SettingsEntity settings, {
    required String city,
    required String country,
    required bool manualOverride,
  }) async {
    if (settings.city == city &&
        settings.country == country &&
        settings.locationManualOverride == manualOverride) {
      return;
    }

    await _settingsRepository.saveSettings(
      settings.copyWith(
        city: city,
        country: country.isEmpty ? null : country,
        locationManualOverride: manualOverride,
      ),
    );
  }

  Map<String, String> _locationMap(SettingsEntity settings) {
    return {
      'city': settings.city,
      'country': settings.country ?? '',
    };
  }

  Map<String, String> _defaultLocation() {
    return {
      'city': 'Makkah',
      'country': 'Saudi Arabia',
    };
  }
}
