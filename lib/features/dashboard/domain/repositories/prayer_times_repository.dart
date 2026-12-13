import 'package:fpdart/fpdart.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';

abstract class PrayerTimesRepository {
  /// Fetch prayer times for a single day.
  /// If not present locally or expired, fetches a month's worth from the API using current settings.
  Future<Either<Failure, PrayerTimesEntity>> getPrayerTimesForDay(
    DateTime date,
  );

  /// Fetch and cache prayer times for a specific month/year.
  Future<Either<Failure, void>> cacheMonthlyPrayerTimes({
    required String city,
    required String country,
    required int method,
    required String madhab,
    required int year,
    required int month,
    String? cacheSignature,
  });
}
