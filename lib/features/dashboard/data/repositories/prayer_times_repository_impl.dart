import 'package:injectable/injectable.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/data/datasources/aladhan_api_client.dart';
import 'package:noor/features/dashboard/data/datasources/offline_prayer_times.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:drift/drift.dart';

@LazySingleton(as: PrayerTimesRepository)
class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final AppDatabase _db;
  final AladhanApiClient _apiClient;
  final SettingsRepository _settingsRepository;

  static const Duration cacheTTL = Duration(days: 30);

  /// Position used to compute times offline. Replaced in tests.
  Future<Coordinates2?> Function() locate = lastKnownCoordinates;

  PrayerTimesRepositoryImpl(
    this._db,
    this._apiClient,
    this._settingsRepository,
  );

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

  ({String city, String country, int method, String madhab}) _resolveLocation(
    SettingsEntity settings,
  ) {
    final city = settings.city.trim().isNotEmpty
        ? settings.city.trim()
        : 'Makkah';
    final country = (settings.country?.trim().isNotEmpty ?? false)
        ? settings.country!.trim()
        : 'Saudi Arabia';
    return (
      city: city,
      country: country,
      method: settings.calculationMethod,
      madhab: settings.madhab,
    );
  }

  String _signatureFor(SettingsEntity settings) {
    final location = _resolveLocation(settings);
    return prayerTimesCacheSignature(
      city: location.city,
      country: location.country,
      method: location.method,
      madhab: location.madhab,
    );
  }

  @override
  Future<Either<Failure, PrayerTimesEntity>> getPrayerTimesForDay(
    DateTime date,
  ) async {
    try {
      final targetDay = localEpochDay(date);

      final settingsResult = await _settingsRepository.getSettings();
      return await settingsResult.fold((failure) async => Left(failure), (
        settings,
      ) async {
        final signature = _signatureFor(settings);

        final query = _db.select(_db.prayerTimes)
          ..where((t) => t.date.equals(targetDay));
        final cachedRow = await query.getSingleOrNull();

        final cacheValid =
            cachedRow != null &&
            settings.prayerTimesCacheSignature == signature &&
            DateTime.now().millisecondsSinceEpoch - cachedRow.fetchedAt <
                cacheTTL.inMilliseconds;

        if (cacheValid) {
          return Right(_toDomain(cachedRow));
        }

        final location = _resolveLocation(settings);
        final cacheResult = await cacheMonthlyPrayerTimes(
          city: location.city,
          country: location.country,
          method: location.method,
          madhab: location.madhab,
          year: date.year,
          month: date.month,
          cacheSignature: signature,
        );

        return await cacheResult.fold(
          (failure) async {
            // Offline with an expired but matching cache: old times beat none.
            if (cachedRow != null &&
                settings.prayerTimesCacheSignature == signature) {
              return Right(_toDomain(cachedRow));
            }
            // Not cached, so the API's times replace these once it is reachable.
            final at = await locate();
            if (at == null) return Left(failure);
            return Right(
              computePrayerTimes(
                at: at,
                date: date,
                method: location.method,
                madhab: location.madhab,
              ),
            );
          },
          (_) async {
            final freshRow = await (_db.select(
              _db.prayerTimes,
            )..where((t) => t.date.equals(targetDay))).getSingleOrNull();

            if (freshRow == null) {
              return Left(
                CacheFailure(
                  'Prayer times were fetched but today\'s entry is missing. '
                  'Check your city and country in Settings.',
                ),
              );
            }
            return Right(_toDomain(freshRow));
          },
        );
      });
    } catch (e) {
      return Left(CacheFailure('Failed to retrieve daily prayer times: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cacheMonthlyPrayerTimes({
    required String city,
    required String country,
    required int method,
    required String madhab,
    required int year,
    required int month,
    String? cacheSignature,
  }) async {
    try {
      final companions = await _apiClient.fetchMonthlyPrayerTimes(
        city: city,
        country: country,
        method: method,
        madhab: madhab,
        year: year,
        month: month,
      );

      // FIX: Delete only the rows for THIS month, not all cached prayer times.
      final firstDay = localEpochDayFromYmd(year, month, 1);
      final lastDay = localEpochDayFromYmd(
        year,
        month,
        _daysInMonth(year, month),
      );

      final signature =
          cacheSignature ??
          prayerTimesCacheSignature(
            city: city,
            country: country,
            method: method,
            madhab: madhab,
          );

      await _db.transaction(() async {
        final row = await (_db.select(
          _db.settings,
        )..where((s) => s.id.equals(1))).getSingleOrNull();
        final sameLocation = row?.prayerTimesCacheSignature == signature;
        final delete = _db.delete(_db.prayerTimes);
        // A new location makes every cached month stale, not only this one.
        if (sameLocation) {
          delete.where((t) => t.date.isBetweenValues(firstDay, lastDay));
        }
        await delete.go();
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.prayerTimes, companions);
        });

        await (_db.update(_db.settings)..where((s) => s.id.equals(1))).write(
          SettingsCompanion(prayerTimesCacheSignature: Value(signature)),
        );
      });

      return const Right(null);
    } catch (e) {
      return Left(
        ServerFailure('Failed to cache monthly prayer times from API: $e'),
      );
    }
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }
}
