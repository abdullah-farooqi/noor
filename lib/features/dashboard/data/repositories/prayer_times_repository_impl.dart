import 'package:injectable/injectable.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/data/datasources/aladhan_api_client.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: PrayerTimesRepository)
class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final AppDatabase _db;
  final AladhanApiClient _apiClient;
  final SettingsRepository _settingsRepository;

  // 30 days cache TTL in milliseconds
  static const int cacheTTL = 30 * 24 * 60 * 60 * 1000;

  PrayerTimesRepositoryImpl(
    this._db,
    this._apiClient,
    this._settingsRepository,
  );

  int _epochDay(DateTime date) =>
      date.toLocal().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  PrayerTimesEntity _toDomain(PrayerTime row) {
    return PrayerTimesEntity(
      date: row.date,
      fajr: DateTime.fromMillisecondsSinceEpoch(row.fajr),
      dhuhr: DateTime.fromMillisecondsSinceEpoch(row.dhuhr),
      asr: DateTime.fromMillisecondsSinceEpoch(row.asr),
      maghrib: DateTime.fromMillisecondsSinceEpoch(row.maghrib),
      isha: DateTime.fromMillisecondsSinceEpoch(row.isha),
    );
  }

  @override
  Future<Either<Failure, PrayerTimesEntity>> getPrayerTimesForDay(DateTime date) async {
    try {
      final targetDay = _epochDay(date);

      // Check cache first
      final query = _db.select(_db.prayerTimes)..where((t) => t.date.equals(targetDay));
      final cachedRow = await query.getSingleOrNull();

      if (cachedRow != null) {
        final age = DateTime.now().millisecondsSinceEpoch - cachedRow.fetchedAt;
        if (age < cacheTTL) {
          return Right(_toDomain(cachedRow));
        }
      }

      // Cache miss or expired: Fetch current settings
      final settingsResult = await _settingsRepository.getSettings();
      return await settingsResult.fold(
        (failure) async => Left(failure),
        (settings) async {
          final city = settings.city.isNotEmpty ? settings.city : 'Karachi';
          final country = settings.country ?? 'Pakistan';
          final method = settings.calculationMethod;

          // Fetch the entire month to populate the cache
          final cacheResult = await cacheMonthlyPrayerTimes(
            city: city,
            country: country,
            method: method,
            year: date.year,
            month: date.month,
          );

          return await cacheResult.fold(
            (failure) => Left(failure),
            (_) async {
              // Retrieve from DB again
              final freshRow = await (_db.select(_db.prayerTimes)
                    ..where((t) => t.date.equals(targetDay)))
                  .getSingleOrNull();

              if (freshRow == null) {
                return Left(CacheFailure('Failed to retrieve prayer times from database after fetching from API.'));
              }
              return Right(_toDomain(freshRow));
            },
          );
        },
      );
    } catch (e) {
      return Left(CacheFailure('Failed to retrieve daily prayer times: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cacheMonthlyPrayerTimes({
    required String city,
    required String country,
    required int method,
    required int year,
    required int month,
  }) async {
    try {
      final companions = await _apiClient.fetchMonthlyPrayerTimes(
        city: city,
        country: country,
        method: method,
        year: year,
        month: month,
      );

      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.prayerTimes, companions);
      });

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to cache monthly prayer times from API: $e'));
    }
  }
}
