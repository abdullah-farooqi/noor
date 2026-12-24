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
      locationManualOverride: row.locationManualOverride,
      lastGraceModeResetDate: row.lastGraceModeResetDate,
      firebaseUid: row.firebaseUid,
      email: row.email,
      displayName: row.displayName,
      isGuest: row.isGuest,
      hasExistingQaza: row.hasExistingQaza,
      enableQazaReminders: row.enableQazaReminders,
      createdAt: row.createdAt,
      graceModeEnabled: row.graceModeEnabled,
      prayerTimesCacheSignature: row.prayerTimesCacheSignature,
      prayerGateEnabled: row.prayerGateEnabled,
      systemOverlayEnabled: row.systemOverlayEnabled,
      systemOverlayPermissionGranted: row.systemOverlayPermissionGranted,
      lastGraceBypassed: row.lastGraceBypassed,
      blockedAppPackagesJson: row.blockedAppPackages,
      adhanPrayers: row.adhanPrayers,
      adhanSound: row.adhanSound ?? '',
      hijriAdjustment: row.hijriAdjustment,
      jumuahEnabled: row.jumuahEnabled,
      jumuahTime: row.jumuahTime,
      jumuahReminder: row.jumuahReminder,
      kahfReminder: row.kahfReminder,
      eventReminders: row.eventReminders,
      jumuahDone: row.jumuahDone,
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
  Stream<SettingsEntity> watchSettings() {
    return (_db.select(
      _db.settings,
    )..where((s) => s.id.equals(1))).watchSingleOrNull().map(
      (row) => row != null ? _toDomainSettings(row) : SettingsEntity.empty(),
    );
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
        locationManualOverride: Value(settings.locationManualOverride),
        lastGraceModeResetDate: Value(settings.lastGraceModeResetDate),
        firebaseUid: Value(settings.firebaseUid),
        email: Value(settings.email),
        displayName: Value(settings.displayName),
        isGuest: Value(settings.isGuest),
        hasExistingQaza: Value(settings.hasExistingQaza),
        enableQazaReminders: Value(settings.enableQazaReminders),
        createdAt: Value(settings.createdAt ?? DateTime.now()),
        graceModeEnabled: Value(settings.graceModeEnabled),
        prayerGateEnabled: Value(settings.prayerGateEnabled),
        systemOverlayEnabled: Value(settings.systemOverlayEnabled),
        systemOverlayPermissionGranted: Value(
          settings.systemOverlayPermissionGranted,
        ),
        lastGraceBypassed: Value(settings.lastGraceBypassed),
        blockedAppPackages: Value(settings.blockedAppPackagesJson),
        adhanPrayers: Value(settings.adhanPrayers),
        adhanSound: Value(settings.adhanSound),
        hijriAdjustment: Value(settings.hijriAdjustment),
        jumuahEnabled: Value(settings.jumuahEnabled),
        jumuahTime: Value(settings.jumuahTime),
        jumuahReminder: Value(settings.jumuahReminder),
        kahfReminder: Value(settings.kahfReminder),
        eventReminders: Value(settings.eventReminders),
        jumuahDone: Value(settings.jumuahDone),
      );

      // Cached prayer times are invalidated by the location signature, not here.
      await _db.into(_db.settings).insertOnConflictUpdate(companion);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save settings: $e'));
    }
  }

  /// Bug 1.10: Saves the onboarding draft inside a Drift transaction WITHOUT
  /// clearing the prayer_times cache. Called as the very first DB write in the
  /// onboarding submit flow so a process-kill mid-flow leaves the row consistent.
  @override
  Future<Either<Failure, void>> saveOnboardingSetup(
    SettingsEntity settings,
  ) async {
    try {
      await _db.transaction(() async {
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
          onboardingComplete: const Value(
            false,
          ), // Always false in draft phase.
          locationManualOverride: Value(settings.locationManualOverride),
          lastGraceModeResetDate: Value(settings.lastGraceModeResetDate),
          firebaseUid: Value(settings.firebaseUid),
          email: Value(settings.email),
          displayName: Value(settings.displayName),
          isGuest: Value(settings.isGuest),
          hasExistingQaza: Value(settings.hasExistingQaza),
          enableQazaReminders: Value(settings.enableQazaReminders),
          createdAt: Value(settings.createdAt ?? DateTime.now()),
          graceModeEnabled: Value(settings.graceModeEnabled),
          prayerGateEnabled: Value(settings.prayerGateEnabled),
          systemOverlayEnabled: Value(settings.systemOverlayEnabled),
          systemOverlayPermissionGranted: Value(
            settings.systemOverlayPermissionGranted,
          ),
          lastGraceBypassed: Value(settings.lastGraceBypassed),
          blockedAppPackages: Value(settings.blockedAppPackagesJson),
          adhanPrayers: Value(settings.adhanPrayers),
          adhanSound: Value(settings.adhanSound),
          hijriAdjustment: Value(settings.hijriAdjustment),
          jumuahEnabled: Value(settings.jumuahEnabled),
          jumuahTime: Value(settings.jumuahTime),
          jumuahReminder: Value(settings.jumuahReminder),
          kahfReminder: Value(settings.kahfReminder),
          eventReminders: Value(settings.eventReminders),
          jumuahDone: Value(settings.jumuahDone),
          // Note: prayerTimesCacheSignature is NOT reset here — no cache exists
          // yet during onboarding. Preserving the default null is correct.
        );
        await _db.into(_db.settings).insertOnConflictUpdate(companion);
      });
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save onboarding setup: $e'));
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

  @override
  Future<Either<Failure, void>> clearAllData() async {
    try {
      await _db.transaction(() async {
        await _db.delete(_db.prayers).go();
        await _db.delete(_db.qazaQueue).go();
        await _db.delete(_db.prayerTimes).go();
        await _db.delete(_db.settings).go();
      });
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to clear all data: $e'));
    }
  }
}
