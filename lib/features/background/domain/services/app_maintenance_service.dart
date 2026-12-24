import 'package:flutter/material.dart' show DateUtils;
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/services/ended_prayers.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

@lazySingleton
class AppMaintenanceService {
  final PrayerRepository _prayerRepository;
  final SettingsRepository _settingsRepository;
  final NotificationSchedulerService _notificationScheduler;
  final PrayerGateAlarmScheduler _prayerGateAlarmScheduler;
  final BackgroundTaskService _backgroundTaskService;
  final PrayerTimesRepository _prayerTimesRepository;

  AppMaintenanceService(
    this._prayerRepository,
    this._settingsRepository,
    this._notificationScheduler,
    this._prayerGateAlarmScheduler,
    this._backgroundTaskService,
    this._prayerTimesRepository,
  );

  Future<Either<Failure, SettingsEntity>>? _appOpenRun;

  /// Start, resume and the dashboard all ask; overlapping runs share one, so
  /// one never cancels what another is scheduling.
  Future<Either<Failure, SettingsEntity>> runAppOpenMaintenance() =>
      _appOpenRun ??= _runAppOpen().whenComplete(() => _appOpenRun = null);

  Future<Either<Failure, SettingsEntity>> _runAppOpen() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      final setupResult = await runDailySetupMaintenance();
      if (setupResult.isLeft()) return setupResult;

      final autoMark = await runAutoMarkMaintenance();
      if (autoMark.isLeft()) return autoMark;
      // Again: a prayer just marked missed may be today's first to make up.
      await _prayerRepository.assignQazaToToday(settings.dailyQazaGoal);

      // Reschedule gate windows on every app open so alarms are always fresh.
      await _prayerGateAlarmScheduler.scheduleUpcomingWindows();

      // Bug 1.8: Schedule the daily plan WorkManager task here (mutation),
      // not in _onLoadDashboard (which is a pure-read path).
      final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(
        DateTime.now(),
      );
      timesResult.fold(
        (_) {},
        (times) => _backgroundTaskService.scheduleDailyPlanAtFajr(times.fajr),
      );

      final heartbeat = await runHeartbeatMaintenance();
      if (heartbeat.isLeft()) return heartbeat;

      return Right(heartbeat.getOrElse((_) => settings));
    });
  }

  Future<Either<Failure, SettingsEntity>> runDailySetupMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      final ensureResult = await _prayerRepository.ensureTodaysPrayersExist();
      if (ensureResult.isLeft()) {
        return ensureResult.map((_) => settings);
      }

      final assignResult = await _prayerRepository.assignQazaToToday(
        settings.dailyQazaGoal,
      );
      if (assignResult.isLeft()) {
        return assignResult.map((_) => settings);
      }

      return Right(settings);
    });
  }

  Future<Either<Failure, SettingsEntity>> runAutoMarkMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      final now = DateTime.now();
      final since = settings.createdAt;
      for (var daysAgo = 0; daysAgo <= 7; daysAgo++) {
        final day = DateTime(now.year, now.month, now.day - daysAgo);
        // Today, yesterday and the first day of use need the prayer windows;
        // any other day is wholly over.
        final partial =
            daysAgo <= 1 || (since != null && DateUtils.isSameDay(day, since));
        final prayers = partial
            ? await _endedOn(day, now, since)
            : kDailyPrayers.toSet();
        if (prayers.isEmpty) continue;
        final result = await _prayerRepository.autoMarkMissed(
          day,
          prayers: prayers,
        );
        if (result.isLeft()) return result.map((_) => settings);
      }
      return Right(settings);
    });
  }

  /// Without prayer times nothing is marked: better late than wrong.
  Future<Set<PrayerName>> _endedOn(
    DateTime day,
    DateTime now,
    DateTime? since,
  ) async {
    final times = (await _prayerTimesRepository.getPrayerTimesForDay(
      day,
    )).toNullable();
    if (times == null) return {};
    final next = (await _prayerTimesRepository.getPrayerTimesForDay(
      DateTime(day.year, day.month, day.day + 1),
    )).toNullable();
    return endedPrayers(
      times,
      next?.fajr ?? times.fajr.add(const Duration(days: 1)),
      now,
      since: since,
      madhab:
          (await _settingsRepository.getSettings()).toNullable()?.madhab ?? '',
    );
  }

  Future<Either<Failure, SettingsEntity>> runHeartbeatMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      // Bug 4: Gate alarms are independent of the notifications toggle.
      // Reschedule them before checking notificationsEnabled so users who
      // have notifications disabled but Prayer Gate enabled still get alarms.
      if (settings.prayerGateEnabled && settings.systemOverlayEnabled) {
        await _prayerGateAlarmScheduler.scheduleUpcomingWindows();
      }

      if (!settings.notificationsEnabled) return Right(settings);

      final notificationResult = await _notificationScheduler
          .configureNotifications(settings, requestPermission: false);

      return notificationResult.fold(Left.new, (updatedSettings) async {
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

  Future<Either<Failure, SettingsEntity>> runWatchdogMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      // Bug 2: Gate alarms must be restored by the watchdog independently of
      // notificationsEnabled (they were previously never rescheduled here).
      if (settings.prayerGateEnabled && settings.systemOverlayEnabled) {
        await _prayerGateAlarmScheduler.scheduleUpcomingWindows();
      }

      if (!settings.notificationsEnabled) return Right(settings);

      final scheduleResult = await _notificationScheduler.scheduleAllReminders(
        settings,
      );
      return scheduleResult.fold(Left.new, (_) => Right(settings));
    });
  }

  Future<Either<Failure, SettingsEntity>> runDailyPlanMaintenance() async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold(Left.new, (settings) async {
      if (!settings.onboardingComplete) return Right(settings);

      final assignResult = await _prayerRepository.assignQazaToToday(
        settings.dailyQazaGoal,
      );
      if (assignResult.isLeft()) {
        return assignResult.map((_) => settings);
      }

      if (settings.notificationsEnabled) {
        final scheduleResult = await _notificationScheduler
            .scheduleQazaReminders(settings);
        if (scheduleResult.isLeft()) {
          return scheduleResult.map((_) => settings);
        }
      }

      return Right(settings);
    });
  }

  bool _settingsChanged(SettingsEntity before, SettingsEntity after) {
    return before.notificationsEnabled != after.notificationsEnabled ||
        before.exactAlarmPermitted != after.exactAlarmPermitted;
  }
}
