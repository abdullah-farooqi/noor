import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class NotificationSchedulerService {
  static const int scheduleAheadDays = 6;
  static const Duration prayerReminderLead = Duration(minutes: 10);

  final NotificationRepository _notificationRepository;
  final PrayerTimesRepository _prayerTimesRepository;

  NotificationSchedulerService(
    this._notificationRepository,
    this._prayerTimesRepository,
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
        final scheduleResult = await schedulePrayerReminders(updated);
        return scheduleResult.fold(Left.new, (_) => Right(updated));
      });
    });
  }

  Future<Either<Failure, void>> schedulePrayerReminders(
    SettingsEntity settings,
  ) async {
    if (!settings.notificationsEnabled) {
      return _notificationRepository.cancelAllReminders();
    }

    final cancelResult = await _notificationRepository.cancelAllReminders();
    if (cancelResult.isLeft()) return cancelResult;

    final now = DateTime.now();
    for (var dayOffset = 0; dayOffset < scheduleAheadDays; dayOffset++) {
      final date = now.add(Duration(days: dayOffset));
      final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(
        date,
      );
      final failure = await timesResult.fold<Future<Failure?>>(
        (failure) async => failure,
        (times) async {
          final scheduleResult = await _scheduleDay(times, settings);
          return scheduleResult.fold((failure) => failure, (_) => null);
        },
      );
      if (failure != null) return Left(failure);
    }

    return const Right(null);
  }

  Future<Either<Failure, void>> _scheduleDay(
    PrayerTimesEntity times,
    SettingsEntity settings,
  ) async {
    final reminders = <({PrayerName prayer, DateTime time, String body})>[
      (
        prayer: PrayerName.fajr,
        time: times.fajr,
        body: "Fajr is coming. Even 2 rak'ahs is a win. You've got this.",
      ),
      (
        prayer: PrayerName.dhuhr,
        time: times.dhuhr,
        body: 'Dhuhr in 10 min. Step away for a moment. Breathe. Pray.',
      ),
      (
        prayer: PrayerName.asr,
        time: times.asr,
        body: "Asr soon. One prayer. That's enough for today.",
      ),
      (
        prayer: PrayerName.maghrib,
        time: times.maghrib,
        body: "Maghrib is in 10 min. Can you pray 2 rak'ahs? You've got this.",
      ),
      (
        prayer: PrayerName.isha,
        time: times.isha,
        body: 'Isha time. End your day with peace. Start small.',
      ),
    ];

    for (final reminder in reminders) {
      final scheduledTime = reminder.time.subtract(prayerReminderLead);
      if (scheduledTime.isBefore(DateTime.now())) continue;

      final result = await _notificationRepository.schedulePrayerReminder(
        id: _notificationId(times.date, reminder.prayer),
        prayerName: reminder.prayer.displayName,
        scheduledTime: scheduledTime,
        body: reminder.body,
        exact: settings.exactAlarmPermitted,
      );
      if (result.isLeft()) return result;
    }

    return const Right(null);
  }

  int _notificationId(int epochDay, PrayerName prayer) {
    return epochDay * 10 + prayer.notificationIdOffset;
  }
}
