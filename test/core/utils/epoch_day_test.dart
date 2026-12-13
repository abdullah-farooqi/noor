import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/data/datasources/aladhan_api_client.dart';

void main() {
  group('localEpochDayFromYmd', () {
    test('matches local midnight epoch day', () {
      final expected =
          DateTime.utc(2024, 6, 14).millisecondsSinceEpoch ~/
              Duration.millisecondsPerDay;

      expect(localEpochDayFromYmd(2024, 6, 14), expected);
      expect(localEpochDay(DateTime(2024, 6, 14, 15, 30)), expected);
    });

    test('gives the same day at any time of day and round-trips', () {
      final early = localEpochDay(DateTime(2024, 6, 14, 0, 1));
      expect(localEpochDay(DateTime(2024, 6, 14, 23, 59)), early);
      expect(dateFromEpochDay(early), DateTime(2024, 6, 14));
    });
  });

  group('prayerTimesCacheSignature', () {
    test('normalizes city and madhab casing', () {
      final a = prayerTimesCacheSignature(
        city: ' Karachi ',
        country: 'Pakistan',
        method: 1,
        madhab: 'hanafi',
      );
      final b = prayerTimesCacheSignature(
        city: 'karachi',
        country: 'pakistan',
        method: 1,
        madhab: 'HANAFI',
      );

      expect(a, b);
    });
  });

  group('AladhanApiClient.schoolForMadhab', () {
    test('maps Hanafi and Shafi correctly', () {
      expect(AladhanApiClient.schoolForMadhab('HANAFI'), 1);
      expect(AladhanApiClient.schoolForMadhab('SHAFI'), 0);
    });
  });
}
