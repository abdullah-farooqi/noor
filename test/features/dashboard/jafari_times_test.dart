import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/data/datasources/offline_prayer_times.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/services/ended_prayers.dart';

void main() {
  test('Ja\'fari times match the AlAdhan API for Qum', () {
    final times = computePrayerTimes(
      at: (latitude: 34.64, longitude: 50.88),
      date: DateTime(2026, 12, 21),
      method: 0,
      madhab: kJafariMadhab,
    );
    // api.aladhan.com method 0, in Tehran time (UTC+3:30).
    void expectTime(DateTime actual, int hour, int minute) {
      final expected = DateTime.utc(
        2026,
        12,
        21,
        hour,
        minute,
      ).subtract(const Duration(hours: 3, minutes: 30));
      expect(
        actual.toUtc().difference(expected).inSeconds.abs(),
        lessThanOrEqualTo(120),
        reason: '$hour:$minute',
      );
    }

    expectTime(times.fajr, 5, 49);
    expectTime(times.asr, 14, 42);
    expectTime(times.maghrib, 17, 17);
    expectTime(times.isha, 18, 9);
  });

  test('a Ja\'fari Dhuhr is not missed when Asr starts', () {
    final day = DateTime(2026, 12, 21);
    DateTime at(int hour) => day.add(Duration(hours: hour));
    final times = PrayerTimesEntity(
      date: 0,
      fajr: at(5),
      dhuhr: at(12),
      asr: at(15),
      maghrib: at(17),
      isha: at(19),
    );
    Set<PrayerName> ended(int hour, String madhab) =>
        endedPrayers(times, at(29), at(hour), madhab: madhab);

    expect(ended(16, 'SHAFI'), contains(PrayerName.dhuhr));
    expect(ended(16, kJafariMadhab), isNot(contains(PrayerName.dhuhr)));
    expect(ended(20, kJafariMadhab), isNot(contains(PrayerName.maghrib)));
    expect(ended(18, kJafariMadhab), contains(PrayerName.asr));
  });

  test('each madhab is offered only its own methods', () {
    expect(calculationMethodFor(kJafariMadhab, 1), 0);
    expect(calculationMethodFor(kJafariMadhab, 7), 7);
    expect(calculationMethodFor('HANAFI', 0), 1);
    expect(calculationMethodFor('SHAFI', 3), 3);
  });
}
