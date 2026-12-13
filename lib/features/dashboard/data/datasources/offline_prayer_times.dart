import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';

typedef Coordinates2 = ({double latitude, double longitude});

/// The last position the OS knows. Works without a network or a new GPS fix,
/// and never prompts for permission.
Future<Coordinates2?> lastKnownCoordinates() async {
  try {
    final at = await Geolocator.getLastKnownPosition();
    return at == null
        ? null
        : (latitude: at.latitude, longitude: at.longitude);
  } catch (e) {
    debugPrint('Offline prayer times: no position: $e');
    return null;
  }
}

/// Astronomical prayer times for when the API is unreachable and nothing is
/// cached. [method] uses the Aladhan API's numbering.
PrayerTimesEntity computePrayerTimes({
  required Coordinates2 at,
  required DateTime date,
  required int method,
  required String madhab,
}) {
  final params = switch (method) {
    2 => CalculationMethod.north_america,
    3 => CalculationMethod.muslim_world_league,
    4 => CalculationMethod.umm_al_qura,
    5 => CalculationMethod.egyptian,
    7 => CalculationMethod.tehran,
    8 || 16 => CalculationMethod.dubai,
    9 => CalculationMethod.kuwait,
    10 => CalculationMethod.qatar,
    11 => CalculationMethod.singapore,
    13 => CalculationMethod.turkey,
    1 => CalculationMethod.karachi,
    _ => CalculationMethod.muslim_world_league,
  }
      .getParameters()
    ..madhab = madhab == 'HANAFI' ? Madhab.hanafi : Madhab.shafi;
  final times = PrayerTimes(
    Coordinates(at.latitude, at.longitude),
    DateComponents.from(date),
    params,
  );
  return PrayerTimesEntity(
    date: localEpochDay(date),
    fajr: times.fajr,
    dhuhr: times.dhuhr,
    asr: times.asr,
    maghrib: times.maghrib,
    isha: times.isha,
  );
}
