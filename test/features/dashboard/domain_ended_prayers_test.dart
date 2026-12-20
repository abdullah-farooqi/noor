import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/services/ended_prayers.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) => DateTime(2026, 3, 2, hour, minute);
  final times = PrayerTimesEntity(
    date: 0,
    fajr: at(5),
    dhuhr: at(12),
    asr: at(16),
    maghrib: at(19),
    isha: at(21),
  );
  final nextFajr = DateTime(2026, 3, 3, 5);
  Set<PrayerName> ended(DateTime now, {DateTime? since}) =>
      endedPrayers(times, nextFajr, now, since: since);

  test('a prayer ends when the next one begins', () {
    expect(ended(at(11, 59)), isEmpty);
    expect(ended(at(12)), {PrayerName.fajr});
    expect(ended(at(18)), {PrayerName.fajr, PrayerName.dhuhr});
  });

  test('Isha stays open until the next Fajr', () {
    expect(ended(at(23, 59)), isNot(contains(PrayerName.isha)));
    expect(ended(nextFajr), PrayerName.values.toSet());
  });

  test('windows closed before first use are not counted', () {
    expect(ended(at(20), since: at(17)), {PrayerName.asr});
  });
}
