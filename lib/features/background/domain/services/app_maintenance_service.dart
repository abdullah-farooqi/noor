import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

@lazySingleton
class AppMaintenanceService {
  final PrayerRepository _prayerRepository;
  final SettingsRepository _settingsRepository;
  final NotificationSchedulerService _notificationScheduler;

  AppMaintenanceService(
    this._prayerRepository,
    this._settingsRepository,
    this._notificationScheduler,
  );

  Future<Either<Failure, SettingsEntity>> runAppOpenMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();

    return await settingsResult.fold((failure) async => Left(failure), (
      settings,
    ) async {
      if (!settings.onboardingComplete) {
        return Right(settings);
      }

      final now = DateTime.now();
      for (var daysAgo = 2; daysAgo <= 7; daysAgo++) {
        final markResult = await _prayerRepository.autoMarkMissed(
          now.subtract(Duration(days: daysAgo)),
        );
        if (markResult.isLeft()) return markResult.map((_) => settings);
      }

      if (!settings.notificationsEnabled) {
        return Right(settings);
      }

      final notificationResult = await _notificationScheduler
          .configureNotifications(settings, requestPermission: false);

      return await notificationResult.fold((failure) async => Left(failure), (
        updatedSettings,
      ) async {
        if (_settingsChanged(settings, updatedSettings)) {
          final saveResult = await _settingsRepository.saveSettings(
            updatedSettings,
          );
          return saveResult.fold(Left.new, (_) => Right(updatedSettings));
        }
        return Right(updatedSettings);
      });
    });
  }

  bool _settingsChanged(SettingsEntity before, SettingsEntity after) {
    return before.notificationsEnabled != after.notificationsEnabled ||
        before.exactAlarmPermitted != after.exactAlarmPermitted;
  }
}
