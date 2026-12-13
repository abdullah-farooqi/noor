import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:drift/drift.dart';

@lazySingleton
class AladhanApiClient {
  final Dio _dio;

  AladhanApiClient(this._dio);

  /// AlAdhan `school`: 0 = Shafi, 1 = Hanafi.
  static int schoolForMadhab(String madhab) {
    return madhab.trim().toUpperCase() == 'HANAFI' ? 1 : 0;
  }

  /// Fetch and parse prayer times for a given month and year.
  /// Returns a list of [PrayerTimesCompanion] ready to insert into Drift.
  Future<List<PrayerTimesCompanion>> fetchMonthlyPrayerTimes({
    required String city,
    required String country,
    required int method,
    required String madhab,
    required int year,
    required int month,
  }) async {
    final trimmedCity = city.trim();
    final trimmedCountry = country.trim();
    if (trimmedCity.isEmpty) {
      throw Exception('City is required to fetch prayer times.');
    }
    if (trimmedCountry.isEmpty) {
      throw Exception('Country is required to fetch prayer times.');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.aladhan.com/v1/calendarByCity/$year/$month',
        queryParameters: {
          'city': trimmedCity,
          'country': trimmedCountry,
          'method': method,
          'school': schoolForMadhab(madhab),
        },
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception(
          'Failed to fetch prayer times: Status ${response.statusCode}',
        );
      }

      final payload = response.data!;
      final status = payload['status'] as String?;
      if (status != null && status.toUpperCase() != 'OK') {
        throw Exception('Aladhan API returned status: $status');
      }

      final dataList = payload['data'];
      if (dataList is! List || dataList.isEmpty) {
        throw Exception('Aladhan API returned no prayer times for this month.');
      }

      final List<PrayerTimesCompanion> companions = [];
      final fetchedAt = DateTime.now().millisecondsSinceEpoch;

      for (final dayData in dataList) {
        if (dayData is! Map<String, dynamic>) continue;

        final dateMap = dayData['date'];
        if (dateMap is! Map<String, dynamic>) continue;

        final gregorian = dateMap['gregorian'];
        if (gregorian is! Map<String, dynamic>) continue;

        final dateString = gregorian['date'] as String?; // e.g. "01-01-2023"
        if (dateString == null || !dateString.contains('-')) continue;

        final parts = dateString.split('-');
        if (parts.length != 3) continue;

        final day = int.parse(parts[0]);
        final monthNum = int.parse(parts[1]);
        final yearNum = int.parse(parts[2]);
        final epochDay = localEpochDayFromYmd(yearNum, monthNum, day);

        final timings = dayData['timings'];
        if (timings is! Map<String, dynamic>) continue;

        // FIX: AlAdhan returns local clock times already (e.g. "04:30 (PKT)").
        // We strip the timezone suffix and construct a LOCAL DateTime so that
        // millisecondsSinceEpoch is the correct absolute instant on that device.
        companions.add(
          PrayerTimesCompanion(
            date: Value(epochDay),
            fajr: Value(
              _parseLocalTime(
                timings['Fajr'] as String,
                yearNum,
                monthNum,
                day,
              ),
            ),
            dhuhr: Value(
              _parseLocalTime(
                timings['Dhuhr'] as String,
                yearNum,
                monthNum,
                day,
              ),
            ),
            asr: Value(
              _parseLocalTime(timings['Asr'] as String, yearNum, monthNum, day),
            ),
            maghrib: Value(
              _parseLocalTime(
                timings['Maghrib'] as String,
                yearNum,
                monthNum,
                day,
              ),
            ),
            isha: Value(
              _parseLocalTime(
                timings['Isha'] as String,
                yearNum,
                monthNum,
                day,
              ),
            ),
            fetchedAt: Value(fetchedAt),
          ),
        );
      }

      if (companions.isEmpty) {
        throw Exception('Aladhan API response could not be parsed.');
      }

      return companions;
    } on DioException catch (e) {
      final message = switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          'Prayer times request timed out. Check your connection.',
        DioExceptionType.connectionError =>
          'No internet connection. Prayer times could not be fetched.',
        _ => e.message ?? 'Network error while fetching prayer times.',
      };
      throw Exception('Aladhan API failure: $message');
    } catch (e) {
      throw Exception('Aladhan API failure: $e');
    }
  }

  /// Parses a time string like "04:30 (PKT)" or "04:30" into a LOCAL epoch-ms.
  ///
  /// AlAdhan always returns the local wall-clock time for the requested city.
  /// We construct a LOCAL [DateTime] — not UTC — so that when we later call
  /// [DateTime.fromMillisecondsSinceEpoch] (which also defaults to local), the
  /// absolute instant is preserved correctly for alarm scheduling.
  int _parseLocalTime(String timeStr, int year, int month, int day) {
    // Strip timezone annotation, e.g. "04:30 (PKT)" → "04:30"
    final cleanTime = timeStr.split(' ')[0].trim();
    final parts = cleanTime.split(':');
    if (parts.length < 2) {
      throw FormatException('Unexpected time format: $timeStr');
    }
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Explicitly mark as local so millisecondsSinceEpoch reflects the device's
    // wall-clock offset.
    final dt = DateTime(year, month, day, hour, minute);
    return dt.millisecondsSinceEpoch;
  }
}
