import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/notifications/domain/services/check_in.dart';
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

  NotificationSchedulerService(
    this._notificationRepository,
    this._adhanReminderScheduler,
    this._qazaReminderScheduler,
    this._systemReminderScheduler,
  );

  Future<Either<Failure, SettingsEntity>> configureNotifications(
    SettingsEntity settings, {
    required bool requestPermission,
  }) async {
    if (!settings.notificationsEnabled) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      return cancelResult.fold(Left.new, (_) => Right(settings));
    }

    final permissionResult = requestPermission
        ? await _notificationRepository.requestPermission()
        : await _notificationRepository.checkPermission();

    return await permissionResult.fold((failure) async => Left(failure), (
      notificationsAllowed,
    ) async {
      if (!notificationsAllowed) {
        // A background check must not flip the user's switch: once Android
        // allows notifications again, the next run brings them back.
        if (!requestPermission) return Right(settings);
        await _notificationRepository.cancelAllReminders();
        return Right(settings.copyWith(notificationsEnabled: false));
      }

      final exactResult = requestPermission
          ? await _notificationRepository.requestExactAlarmPermission()
          : await _notificationRepository.canScheduleExactAlarms();

      return await exactResult.fold((failure) async => Left(failure), (
        exactAllowed,
      ) async {
        final updated = settings.copyWith(
          notificationsEnabled: true,
          exactAlarmPermitted: exactAllowed,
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
      return _notificationRepository.cancelAllReminders();
    }

    // Keep what is scheduled if today's times cannot be worked out again.
    final ready = await _adhanReminderScheduler.checkTimes();
    if (ready.isLeft()) return ready;

    final cancelResult = await _notificationRepository.cancelAllReminders(
      keepSnoozes: true,
    );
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

  /// Removes the "Did you pray?" of [day] (today) once the prayer is logged.
  Future<void> cancelCheckIn(PrayerName prayer, [DateTime? day]) =>
      _notificationRepository.cancel(
        checkInId(localEpochDay(day ?? DateTime.now()), prayer),
      );

  Future<Either<Failure, void>> scheduleQazaReminders(SettingsEntity settings) {
    return _qazaReminderScheduler.scheduleQazaReminders(settings);
  }

  Future<Either<Failure, void>> scheduleEveningSummaries(
    SettingsEntity settings,
  ) {
    return _systemReminderScheduler.scheduleEveningSummaries(settings);
  }

  Future<Either<Failure, void>> scheduleWeeklyReset(SettingsEntity settings) {
    return _systemReminderScheduler.scheduleWeeklyReset(settings);
  }
}
