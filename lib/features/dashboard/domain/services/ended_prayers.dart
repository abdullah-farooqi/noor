import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';

/// Prayers of [times]' day whose window had closed by [now]. A window that
/// closed before [since] (first use of the app) does not count.
Set<PrayerName> endedPrayers(
  PrayerTimesEntity times,
  DateTime nextFajr,
  DateTime now, {
  DateTime? since,
  String madhab = '',
}) {
  // shortcut: Fajr runs to Dhuhr. It ends at sunrise, which is not stored.
  // shortcut: Ja'fari Dhuhr and Asr run to sunset and Maghrib and Isha to
  // midnight. Neither is stored, so they close at Maghrib and next Fajr, later
  // rather than too early.
  final ends = madhab == kJafariMadhab
      ? [times.dhuhr, times.maghrib, times.maghrib, nextFajr, nextFajr]
      : [times.dhuhr, times.asr, times.maghrib, times.isha, nextFajr];
  return {
    for (final (i, prayer) in kDailyPrayers.indexed)
      if (!ends[i].isAfter(now) && (since == null || ends[i].isAfter(since)))
        prayer,
  };
}
