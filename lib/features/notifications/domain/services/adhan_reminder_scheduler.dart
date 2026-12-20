import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/calendar/domain/hijri_date.dart';
import 'package:noor/features/calendar/domain/islamic_events.dart';
import 'package:noor/features/calendar/domain/jumuah.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/check_in.dart';
import 'package:noor/features/prayer_gate/domain/utils/blocked_apps_codec.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class AdhanReminderScheduler {
  static const int scheduleAheadDays = 6;
  static const Duration prayerReminderLead = Duration(minutes: 10);
  static const Duration jumuahReminderLead = Duration(hours: 1);
  static const Duration checkInDelay = Duration(minutes: 30);

  final NotificationRepository _notificationRepository;
  final PrayerTimesRepository _prayerTimesRepository;
  final PrayerRepository _prayerRepository;

  AdhanReminderScheduler(
    this._notificationRepository,
    this._prayerTimesRepository,
    this._prayerRepository,
  );

  Future<Either<Failure, void>> checkTimes() async =>
      (await _prayerTimesRepository.getPrayerTimesForDay(
        DateTime.now(),
      )).map((_) {});

  Future<Either<Failure, void>> schedulePrayerReminders(
    SettingsEntity settings, {
    bool cancelExisting = true,
  }) async {
    if (!settings.notificationsEnabled) {
      return _notificationRepository.cancelAllReminders();
    }

    if (cancelExisting) {
      final cancelResult = await _notificationRepository.cancelAllReminders(
        keepSnoozes: true,
      );
      if (cancelResult.isLeft()) return cancelResult;
    }

    final now = DateTime.now();
    // App blocking asks on its own screen, and a "Yes" given to a closed app
    // could not switch the native blocker off.
    final gateAsks =
        settings.prayerGateEnabled &&
        settings.systemOverlayEnabled &&
        parseBlockedAppPackages(settings.blockedAppPackagesJson).isNotEmpty;
    final logs = (await _prayerRepository.getWeeklySummary()).toNullable();
    final logged = <int>{
      for (final l in logs ?? const <PrayerEntry>[])
        if (l.status != PrayerStatus.notLogged) checkInId(l.date, l.prayerName),
    };
    final scheduledAdhanPrayers = <PrayerName>{};
    // Some phones hold alarms while an app is closed and fire them all when it
    // is opened. Clear the ones too old to be ringing.
    final yesterday = localEpochDay(DateTime(now.year, now.month, now.day - 1));
    for (final prayer in PrayerName.values) {
      await _clearDelivered(yesterday, prayer);
    }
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
            logged: logged,
            checkIns: !Platform.isIOS && !gateAsks,
            scheduledAdhanPrayers: scheduledAdhanPrayers,
            dayOffset: dayOffset,
          );
          if (scheduleResult.isLeft()) {
            return scheduleResult.getLeft().toNullable();
          }
          final calendarResult = await _scheduleCalendarDay(
            date,
            times,
            settings,
            now: now,
          );
          return calendarResult.getLeft().toNullable();
        },
      );
      if (failure != null) {
        // A later day without times must not stop the reminders after this one.
        if (dayOffset == 0) return Left(failure);
        break;
      }
    }

    return const Right(null);
  }

  Future<Either<Failure, void>> _schedulePrayerDay(
    PrayerTimesEntity times,
    SettingsEntity settings, {
    required DateTime now,
    required Set<int> logged,
    required bool checkIns,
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
      if (!reminder.time
          .add(NotificationRepository.adhanTimeout)
          .isAfter(now)) {
        await _clearDelivered(times.date, reminder.prayer);
      }
      final jumuah = reminder.prayer.isJumuahOn(
        reminder.time,
        attends: settings.jumuahEnabled,
      );
      // iOS keeps only 64 pending notifications.
      if (settings.adhanOn(reminder.prayer) &&
          reminder.time.isAfter(now) &&
          (!Platform.isIOS || dayOffset < 3)) {
        final adhan = await _notificationRepository.scheduleAdhan(
          id: _notificationId(times.date, reminder.prayer) + 5,
          prayer: reminder.prayer,
          scheduledTime: reminder.time,
          jumuah: jumuah,
          exact: settings.exactAlarmPermitted,
          sound: settings.adhanSound,
        );
        if (adhan.isLeft()) return adhan;
      }

      final checkAt =
          (jumuah
                  ? jumuahTimeOn(
                      reminder.time,
                      settings.jumuahTime,
                      reminder.time,
                    )!
                  : reminder.time)
              .add(checkInDelay);
      final checkIn = checkInId(times.date, reminder.prayer);
      if (checkIns && checkAt.isAfter(now) && !logged.contains(checkIn)) {
        final asked = await _notificationRepository.scheduleCheckIn(
          id: checkIn,
          title:
              'Did you pray ${reminder.prayer.nameOn(reminder.time, attends: settings.jumuahEnabled)}?',
          scheduledTime: checkAt,
          payload: checkInPayload(times.date, reminder.prayer),
          exact: settings.exactAlarmPermitted,
        );
        if (asked.isLeft()) return asked;
      }

      if (jumuah && settings.jumuahReminder) {
        // Replaces the usual reminder, early enough to get ready.
        final start = jumuahTimeOn(
          reminder.time,
          settings.jumuahTime,
          reminder.time,
        )!;
        final at = start.subtract(jumuahReminderLead);
        if (at.isBefore(now)) continue;
        final result = await _notificationRepository.scheduleCalendarNotice(
          id: _notificationId(times.date, reminder.prayer),
          title: "Jumu'ah at ${DateFormat.jm().format(start)}",
          body: 'Ghusl, clean clothes, and set out early for the khutbah.',
          scheduledTime: at,
          exact: settings.exactAlarmPermitted,
          payload: NotificationRepositoryImpl.buildPayload(
            route: '/calendar',
            scheduledFor: at,
          ),
        );
        if (result.isLeft()) return result;
        continue;
      }

      final scheduledTime = reminder.time.subtract(prayerReminderLead);
      if (scheduledTime.isBefore(now)) continue;

      final result = await _notificationRepository.schedulePrayerReminder(
        id: _notificationId(times.date, reminder.prayer),
        prayerName: reminder.prayer.nameOn(
          reminder.time,
          attends: settings.jumuahEnabled,
        ),
        scheduledTime: scheduledTime,
        body: jumuah ? 'Step away for a moment. Breathe. Pray.' : reminder.body,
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

  /// Surah al-Kahf on Friday morning, and notice of tomorrow's Islamic event.
  Future<Either<Failure, void>> _scheduleCalendarDay(
    DateTime date,
    PrayerTimesEntity times,
    SettingsEntity settings, {
    required DateTime now,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    Future<Either<Failure, void>> send(
      int id,
      DateTime at,
      String title,
      String body,
    ) async {
      if (!at.isAfter(now)) return const Right(null);
      return _notificationRepository.scheduleCalendarNotice(
        id: id,
        title: title,
        scheduledTime: at,
        body: body,
        exact: settings.exactAlarmPermitted,
        payload: NotificationRepositoryImpl.buildPayload(
          route: '/calendar',
          scheduledFor: at,
        ),
      );
    }

    if (settings.kahfReminder && day.weekday == DateTime.friday) {
      final result = await send(
        900000 + localEpochDay(day),
        day.add(const Duration(hours: 9)),
        'Surah al-Kahf',
        'It is Friday. Read it any time before Maghrib.',
      );
      if (result.isLeft()) return result;
    }

    if (settings.eventReminders) {
      final tomorrow = DateTime(day.year, day.month, day.day + 1);
      final event = eventsOn(
        hijriOf(tomorrow, adjust: settings.hijriAdjustment),
      ).firstOrNull;
      // A run of days with one name (Tashriq) is announced once.
      final continuing = eventsOn(
        hijriOf(day, adjust: settings.hijriAdjustment),
      ).any((e) => e.name == event?.name);
      if (event != null && !continuing) {
        // Maghrib: the Islamic day of the event begins now.
        final result = await send(
          930000 + localEpochDay(day),
          times.maghrib.add(const Duration(minutes: 30)),
          'Tomorrow: ${event.name}',
          event.note,
        );
        if (result.isLeft()) return result;
      }
    }
    return const Right(null);
  }

  Future<void> _clearDelivered(int epochDay, PrayerName prayer) async {
    final id = _notificationId(epochDay, prayer);
    await _notificationRepository.cancel(id);
    await _notificationRepository.cancel(id + 5);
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
