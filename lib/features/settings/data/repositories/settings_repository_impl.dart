import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final AppDatabase _db;

  SettingsRepositoryImpl(this._db);

  SettingsEntity _toDomainSettings(Setting row) {
    return SettingsEntity(
      name: row.name,
      city: row.city,
      country: row.country,
      calculationMethod: row.calculationMethod,
      madhab: row.madhab,
      dailyQazaGoal: row.dailyQazaGoal,
      streaksVisible: row.streaksVisible,
      notificationsEnabled: row.notificationsEnabled,
      exactAlarmPermitted: row.exactAlarmPermitted,
      batteryWhitelistConfirmed: row.batteryWhitelistConfirmed,
      onboardingComplete: row.onboardingComplete,
      lastGraceModeResetDate: row.lastGraceModeResetDate,
    );
  }

  @override
  Future<Either<Failure, SettingsEntity>> getSettings() async {
    try {
      final query = _db.select(_db.settings)..where((s) => s.id.equals(1));
      final row = await query.getSingleOrNull();
      if (row == null) {
        // Return empty settings
        return Right(SettingsEntity.empty());
      }
      return Right(_toDomainSettings(row));
    } catch (e) {
      return Left(CacheFailure('Failed to get settings: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveSettings(SettingsEntity settings) async {
    try {
      final companion = SettingsCompanion(
        id: const Value(1),
        name: Value(settings.name),
        city: Value(settings.city),
        country: Value(settings.country),
        calculationMethod: Value(settings.calculationMethod),
        madhab: Value(settings.madhab),
        dailyQazaGoal: Value(settings.dailyQazaGoal),
        streaksVisible: Value(settings.streaksVisible),
        notificationsEnabled: Value(settings.notificationsEnabled),
        exactAlarmPermitted: Value(settings.exactAlarmPermitted),
        batteryWhitelistConfirmed: Value(settings.batteryWhitelistConfirmed),
        onboardingComplete: Value(settings.onboardingComplete),
        lastGraceModeResetDate: Value(settings.lastGraceModeResetDate),
      );

      await _db.into(_db.settings).insertOnConflictUpdate(companion);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save settings: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> setOnboardingComplete(bool complete) async {
    try {
      final query = _db.select(_db.settings)..where((s) => s.id.equals(1));
      final row = await query.getSingleOrNull();

      if (row == null) {
        // No settings row exists yet — insert a default with the flag set
        await _db
            .into(_db.settings)
            .insert(
              SettingsCompanion(
                id: const Value(1),
                onboardingComplete: Value(complete),
              ),
            );
      } else {
        // FIX #5: Use targeted update instead of full-row upsert to avoid
        //         wiping all other columns to their defaults.
        await (_db.update(_db.settings)..where((s) => s.id.equals(1))).write(
          SettingsCompanion(onboardingComplete: Value(complete)),
        );
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to set onboarding status: $e'));
    }
  }
}
