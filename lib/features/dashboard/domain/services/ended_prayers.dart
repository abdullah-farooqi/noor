import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';

/// Prayers of [times]' day whose window had closed by [now]. A window that
/// closed before [since] (first use of the app) does not count.
Set<PrayerName> endedPrayers(
  PrayerTimesEntity times,
  DateTime nextFajr,
  DateTime now, {
  DateTime? since,
}) {
  // shortcut: Fajr runs to Dhuhr. It ends at sunrise, which is not stored.
  final ends = [times.dhuhr, times.asr, times.maghrib, times.isha, nextFajr];
  return {
    for (final (i, prayer) in kDailyPrayers.indexed)
      if (!ends[i].isAfter(now) && (since == null || ends[i].isAfter(since)))
        prayer,
  };
}
