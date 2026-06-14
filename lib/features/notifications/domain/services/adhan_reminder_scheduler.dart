import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/services/adhan_alarm_scheduler.dart';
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
  final AdhanAlarmScheduler _adhanAlarmScheduler;

  AdhanReminderScheduler(
    this._notificationRepository,
    this._prayerTimesRepository,
    this._adhanAlarmScheduler,
  );

  Future<Either<Failure, void>> schedulePrayerReminders(
    SettingsEntity settings, {
    bool cancelExisting = true,
  }) async {
    if (!settings.notificationsEnabled) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      return await cancelResult.fold(Left.new, (_) async {
        for (final prayer in kDailyPrayers) {
          await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
        }
        return const Right(null);
      });
    }

    if (!settings.enableAdhanAlerts) {
      for (final prayer in kDailyPrayers) {
        await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
      }
      return const Right(null);
    }

    if (cancelExisting) {
      final cancelResult = await _notificationRepository.cancelAllReminders();
      if (cancelResult.isLeft()) return cancelResult;
      for (final prayer in kDailyPrayers) {
        await _adhanAlarmScheduler.cancelAdhanAlarm(prayer.dbValue);
      }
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
      if (reminder.time.isAfter(now) &&
          scheduledAdhanPrayers.add(reminder.prayer)) {
        await _adhanAlarmScheduler.scheduleAdhanAlarm(
          prayerName: reminder.prayer.dbValue,
          prayerTime: reminder.time,
        );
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
}
