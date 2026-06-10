import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:drift/drift.dart';

@lazySingleton
class AladhanApiClient {
  final Dio _dio;

  AladhanApiClient(this._dio);

  /// Fetch and parse prayer times for a given month and year.
  /// Returns a list of [PrayerTimesCompanion] ready to insert into Drift.
  Future<List<PrayerTimesCompanion>> fetchMonthlyPrayerTimes({
    required String city,
    required String country,
    required int method, // calculation method
    required int year,
    required int month,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.aladhan.com/v1/calendarByCity/$year/$month',
        queryParameters: {
          'city': city,
          'country': country,
          'method': method,
        },
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception('Failed to fetch prayer times: Status ${response.statusCode}');
      }

      final dataList = response.data['data'] as List<dynamic>;
      final List<PrayerTimesCompanion> companions = [];

      for (final dayData in dataList) {
        final gregorian = dayData['date']['gregorian'];
        final dateString = gregorian['date'] as String; // e.g. "01-01-2023"
        final parts = dateString.split('-');
        final day = int.parse(parts[0]);
        final monthNum = int.parse(parts[1]);
        final yearNum = int.parse(parts[2]);

        // Use UTC to get a consistent epoch day regardless of the user's timezone.
        final dateObj = DateTime.utc(yearNum, monthNum, day);
        final epochDay = dateObj.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

        final timings = dayData['timings'] as Map<String, dynamic>;

        companions.add(
          PrayerTimesCompanion(
            date: Value(epochDay),
            fajr: Value(_parseTime(timings['Fajr'] as String, dateObj)),
            dhuhr: Value(_parseTime(timings['Dhuhr'] as String, dateObj)),
            asr: Value(_parseTime(timings['Asr'] as String, dateObj)),
            maghrib: Value(_parseTime(timings['Maghrib'] as String, dateObj)),
            isha: Value(_parseTime(timings['Isha'] as String, dateObj)),
            fetchedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
      }

      return companions;
    } catch (e) {
      throw Exception('Aladhan API failure: $e');
    }
  }

  /// Parses a time string like "04:30 (PKT)" or "04:30" for a given date
  /// and returns the Unix epoch timestamp in milliseconds.
  int _parseTime(String timeStr, DateTime date) {
    // Remove any timezone details in parentheses (e.g. " (PKT)")
    final cleanTime = timeStr.split(' ')[0];
    final parts = cleanTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final dt = DateTime(date.year, date.month, date.day, hour, minute);
    return dt.millisecondsSinceEpoch;
  }
}
