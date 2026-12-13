import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class AdhanReminderScheduler {
  static const int scheduleAheadDays = 6;
  static const Duration prayerReminderLead = Duration(minutes: 10);

  final NotificationRepository _notificationRepository;
  final PrayerTimesRepository _prayerTimesRepository;

  AdhanReminderScheduler(
    this._notificationRepository,
    this._prayerTimesRepository,
  );

  Future<Either<Failure, void>> schedulePrayerReminders(
    SettingsEntity settings, {
    bool cancelExisting = true,
  }) async {
    if (!settings.notificationsEnabled) {
      return _notificationRepository.cancelAllReminders();
    }

    if (cancelExisting) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      if (cancelResult.isLeft()) return cancelResult;
    }

    final now = DateTime.now();
    final scheduledAdhanPrayers = <PrayerName>{};
    for (var dayOffset = 0; dayOffset < scheduleAheadDays; dayOffset++) {
      final date = now.add(Duration(days: dayOffset));
      final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(
        date,
      );
      final failure = await timesResult.fold<Future<Failure?>>(
        (failure) async => failure,
        (times) async {
          final scheduleResult = await _schedulePrayerDay(
            times,
            settings,
            now: now,
            scheduledAdhanPrayers: scheduledAdhanPrayers,
            dayOffset: dayOffset,
          );
          return scheduleResult.fold((failure) => failure, (_) => null);
        },
      );
      if (failure != null) return Left(failure);
    }

    return const Right(null);
  }

  Future<Either<Failure, void>> _schedulePrayerDay(
    PrayerTimesEntity times,
    SettingsEntity settings, {
    required DateTime now,
    required Set<PrayerName> scheduledAdhanPrayers,
    required int dayOffset,
  }) async {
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
      // iOS keeps only 64 pending notifications.
      if (settings.adhanOn(reminder.prayer) &&
          reminder.time.isAfter(now) &&
          (!Platform.isIOS || dayOffset < 3)) {
        final adhan = await _notificationRepository.scheduleAdhan(
          id: _notificationId(times.date, reminder.prayer) + 5,
          prayer: reminder.prayer,
          scheduledTime: reminder.time,
          exact: settings.exactAlarmPermitted,
          sound: settings.adhanSound,
        );
        if (adhan.isLeft()) return adhan;
      }

      final scheduledTime = reminder.time.subtract(prayerReminderLead);
      if (scheduledTime.isBefore(now)) continue;

      final result = await _notificationRepository.schedulePrayerReminder(
        id: _notificationId(times.date, reminder.prayer),
        prayerName: reminder.prayer.displayName,
        scheduledTime: scheduledTime,
        body: reminder.body,
        exact: settings.exactAlarmPermitted,
        payload: NotificationRepositoryImpl.buildPayload(
          prayer: reminder.prayer.dbValue,
          scheduledFor: scheduledTime,
        ),
      );
      if (result.isLeft()) return result;
    }

    return const Right(null);
  }

  int _notificationId(int epochDay, PrayerName prayer) {
    return epochDay * 10 + prayer.notificationIdOffset;
  }

  /// Called by the WorkManager heartbeat after an alarm fires so the next
  /// upcoming slot is re-registered. (Bug 1.1)
  Future<Either<Failure, void>> reschedulePendingAlarms(
    SettingsEntity settings,
  ) async {
    return schedulePrayerReminders(settings, cancelExisting: true);
  }
}
