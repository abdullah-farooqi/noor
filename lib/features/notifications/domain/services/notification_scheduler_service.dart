import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/services/adhan_alarm_scheduler.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/adhan_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/qaza_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/system_reminder_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class NotificationSchedulerService {
  final NotificationRepository _notificationRepository;
  final AdhanReminderScheduler _adhanReminderScheduler;
  final QazaReminderScheduler _qazaReminderScheduler;
  final SystemReminderScheduler _systemReminderScheduler;
  final AdhanAlarmScheduler _adhanAlarmScheduler;

  NotificationSchedulerService(
    this._notificationRepository,
    this._adhanReminderScheduler,
    this._qazaReminderScheduler,
    this._systemReminderScheduler,
    this._adhanAlarmScheduler,
  );

  Future<Either<Failure, SettingsEntity>> configureNotifications(
    SettingsEntity settings, {
    required bool requestPermission,
  }) async {
    if (!settings.notificationsEnabled) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      return await cancelResult.fold(Left.new, (_) async {
        for (final prayer in kDailyPrayers) {
          await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
        }
        return Right(settings);
      });
    }

    final permissionResult = requestPermission
        ? await _notificationRepository.requestPermission()
        : await _notificationRepository.checkPermission();

    return await permissionResult.fold((failure) async => Left(failure), (
      notificationsAllowed,
    ) async {
      if (!notificationsAllowed) {
        await _notificationRepository.cancelAllReminders();
        for (final prayer in kDailyPrayers) {
          await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
        }
        return Right(settings.copyWith(notificationsEnabled: false));
      }

      final exactResult = requestPermission
          ? await _notificationRepository.requestExactAlarmPermission()
          : await _notificationRepository.canScheduleExactAlarms();

      return await exactResult.fold((failure) async => Left(failure), (
        exactAllowed,
      ) async {
        final adhanExactAllowed = await _adhanAlarmScheduler
            .ensureExactAlarmPermission();

        final updated = settings.copyWith(
          notificationsEnabled: true,
          exactAlarmPermitted: exactAllowed && adhanExactAllowed,
        );
        final scheduleResult = await scheduleAllReminders(updated);
        return scheduleResult.fold(Left.new, (_) => Right(updated));
      });
    });
  }

  Future<Either<Failure, void>> scheduleAllReminders(
    SettingsEntity settings,
  ) async {
    if (!settings.notificationsEnabled) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      return await cancelResult.fold(Left.new, (_) async {
        for (final prayer in kDailyPrayers) {
          await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
        }
        return const Right(null);
      });
    }

    final cancelResult = await _notificationRepository.cancelAllReminders();
    if (cancelResult.isLeft()) return cancelResult;

    final prayerResult = await schedulePrayerReminders(
      settings,
      cancelExisting: false,
    );
    if (prayerResult.isLeft()) return prayerResult;

    final qazaResult = await scheduleQazaReminders(settings);
    if (qazaResult.isLeft()) return qazaResult;

    final eveningResult = await scheduleEveningSummaries(settings);
    if (eveningResult.isLeft()) return eveningResult;

    return scheduleWeeklyReset(settings);
  }

  Future<Either<Failure, void>> schedulePrayerReminders(
    SettingsEntity settings, {
    bool cancelExisting = true,
  }) {
    return _adhanReminderScheduler.schedulePrayerReminders(
      settings,
      cancelExisting: cancelExisting,
    );
  }

  Future<Either<Failure, void>> scheduleQazaReminders(
    SettingsEntity settings,
  ) {
    return _qazaReminderScheduler.scheduleQazaReminders(settings);
  }

  Future<Either<Failure, void>> scheduleEveningSummaries(
    SettingsEntity settings,
  ) {
    return _systemReminderScheduler.scheduleEveningSummaries(settings);
  }

  Future<Either<Failure, void>> scheduleWeeklyReset(
    SettingsEntity settings,
  ) {
    return _systemReminderScheduler.scheduleWeeklyReset(settings);
  }

  Future<bool> hasUpcomingNotificationsWithin(Duration window) async {
    final result = await _notificationRepository
        .getNextScheduledNotificationTime();
    return result.fold((_) => false, (next) {
      if (next == null) return false;
      return next.isBefore(DateTime.now().add(window));
    });
  }
}
