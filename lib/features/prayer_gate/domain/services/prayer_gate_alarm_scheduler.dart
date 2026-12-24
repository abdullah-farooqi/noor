import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/prayer_gate/domain/utils/blocked_apps_codec.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

/// Schedules native AlarmManager exact alarms for each prayer gate window so
/// the [PrayerGateMonitorService] starts/stops at the correct wall-clock times
/// **regardless of whether the Flutter engine is running**.
///
/// Prayer times are fetched from the DB,
/// and one START + one STOP PendingIntent is registered per prayer per day.
@lazySingleton
class PrayerGateAlarmScheduler {
  /// Keep both in step with PrayerGateAlarms.cancelAll.
  static const int _daysArmed = 7;
  static const int _yesterdayIndex = _daysArmed;

  final SettingsRepository _settingsRepository;
  final PrayerTimesRepository _prayerTimesRepository;
  final PrayerGatePlatform _platform;
  final NotificationRepository _notificationRepository;

  PrayerGateAlarmScheduler(
    this._settingsRepository,
    this._prayerTimesRepository,
    this._platform,
    this._notificationRepository,
  );

  /// Reads today's (and tomorrow's Fajr) prayer times from the local DB,
  /// cancels all stale gate alarms, then schedules fresh ones for every
  /// upcoming window that is still in the future.
  ///
  /// Safe to call multiple times — each call replaces the previous alarms.
  Future<void> scheduleUpcomingWindows() async {
    // 1. Load settings — abort if Prayer Gate feature is disabled.
    final settingsResult = await _settingsRepository.getSettings();
    if (settingsResult.isLeft()) return;
    final settings = settingsResult.getOrElse(
      (_) => throw StateError('unreachable'),
    );

    if (!settings.onboardingComplete ||
        !settings.prayerGateEnabled ||
        !settings.systemOverlayEnabled) {
      // Bug 5: respect the overlay toggle
      await cancelAll();
      return;
    }

    // 2. Parse blocked packages — abort if the list is empty (nothing to block).
    final blocked = parseBlockedAppPackages(settings.blockedAppPackagesJson);
    if (blocked.isEmpty) {
      await cancelAll();
      return;
    }

    // 3. Cancel all existing alarms before scheduling fresh ones.
    await _platform.cancelAllGateWindows();

    final now = DateTime.now();

    // 4. Schedule windows for today.
    final todayResult = await _prayerTimesRepository.getPrayerTimesForDay(now);
    // Before Fajr, last night's Isha window is still open and was just cancelled.
    if (todayResult.fold((_) => false, (t) => now.isBefore(t.fajr))) {
      final yesterdayResult = await _prayerTimesRepository.getPrayerTimesForDay(
        now.subtract(const Duration(days: 1)),
      );
      await yesterdayResult.fold(
        (_) async {},
        (times) async => _scheduleWindowsForDay(
          times: times,
          dayIndex: _yesterdayIndex,
          blockedPackages: blocked,
          graceModeEnabled: settings.graceModeEnabled,
          now: now,
        ),
      );
    }
    await todayResult.fold(
      (_) async {},
      (times) async => _scheduleWindowsForDay(
        times: times,
        dayIndex: 0, // Bug 1: today
        blockedPackages: blocked,
        graceModeEnabled: settings.graceModeEnabled,
        now: now,
      ),
    );

    // 5. The days ahead: a closed app cannot arm more (the native channel
    // lives in MainActivity).
    for (var ahead = 1; ahead < _daysArmed; ahead++) {
      final result = await _prayerTimesRepository.getPrayerTimesForDay(
        DateTime(now.year, now.month, now.day + ahead),
      );
      final times = result.toNullable();
      if (times == null) break;
      await _scheduleWindowsForDay(
        times: times,
        dayIndex: ahead,
        blockedPackages: blocked,
        graceModeEnabled: settings.graceModeEnabled,
        now: now,
      );
    }
  }

  /// Cancels all gate window alarms and the scheduled sticky notification.
  Future<void> cancelAll() async {
    await _platform.cancelAllGateWindows();
    await _platform.stopMonitoring();
    await _notificationRepository.cancelPrayerGateStickyReminder();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _scheduleWindowsForDay({
    required PrayerTimesEntity times,
    required int dayIndex, // days from today; _yesterdayIndex for last night
    required List<String> blockedPackages,
    required bool graceModeEnabled,
    required DateTime now,
  }) async {
    final windows = _buildWindows(times);

    for (final w in windows) {
      // Skip windows that have already completely passed.
      if (w.end.isBefore(now)) continue;

      // Schedule the native AlarmManager alarm (start + stop).
      // Bug 1: pass dayIndex so request codes are unique per day.
      await _platform.scheduleGateWindow(
        prayerName: w.prayer.dbValue,
        dayOffset: dayIndex,
        windowStart: w.start,
        windowEnd: w.end,
        blockedPackages: blockedPackages,
        graceBypassAvailable: graceModeEnabled,
      );

      // Bug 3: Do NOT call schedulePrayerGateWindowNotification here.
      // zonedSchedule() silently drops the `ongoing:true` flag — the OS
      // does not honour it for scheduled (AlarmManager-delivered) notifications.
      // The PrayerGateMonitorService foreground notification (started by
      // PrayerGateAlarmReceiver.ACTION_START) is already non-dismissable and
      // serves as the sticky reminder. The reactive show() path in
      // PrayerGateStickyNotificationService covers the in-window case.
    }
  }

  List<({PrayerName prayer, DateTime start, DateTime end})> _buildWindows(
    PrayerTimesEntity times,
  ) {
    return [
      (prayer: PrayerName.fajr, start: times.fajr, end: times.dhuhr),
      (prayer: PrayerName.dhuhr, start: times.dhuhr, end: times.asr),
      (prayer: PrayerName.asr, start: times.asr, end: times.maghrib),
      (prayer: PrayerName.maghrib, start: times.maghrib, end: times.isha),
      (
        prayer: PrayerName.isha,
        start: times.isha,
        end: times.fajr.add(const Duration(days: 1)),
      ),
    ];
  }
}
