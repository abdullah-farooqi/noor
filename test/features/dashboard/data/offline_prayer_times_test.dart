import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/dashboard/data/datasources/offline_prayer_times.dart';

void main() {
  test('computes five ordered times; Hanafi asr is later', () {
    final date = DateTime(2026, 3, 21);
    const karachi = (latitude: 24.86, longitude: 67.01);
    final hanafi = computePrayerTimes(
      at: karachi,
      date: date,
      method: 1,
      madhab: 'HANAFI',
    );
    final shafi = computePrayerTimes(
      at: karachi,
      date: date,
      method: 1,
      madhab: 'SHAFI',
    );
    final order = [
      hanafi.fajr,
      hanafi.dhuhr,
      hanafi.asr,
      hanafi.maghrib,
      hanafi.isha,
    ];
    expect(order, [...order]..sort());
    expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    // Solar noon in Karachi on the equinox is about 07:39 UTC.
    expect(hanafi.dhuhr.toUtc().hour, 7);
  });
}
