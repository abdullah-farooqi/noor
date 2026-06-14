import 'dart:convert';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:noor/features/adhan/domain/entities/adhan_preference.dart';
import 'package:noor/features/adhan/domain/repositories/adhan_preference_repository.dart';

@lazySingleton
class AdhanAlarmScheduler {
  final AdhanPreferenceRepository _preferenceRepository;
  final FlutterLocalNotificationsPlugin _notifications;

  AdhanAlarmScheduler(this._preferenceRepository, this._notifications);

  Future<bool> ensureExactAlarmPermission({bool request = false}) async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.scheduleExactAlarm.status;
    if (status.isGranted) return true;
    if (!request) return false;

    final result = await Permission.scheduleExactAlarm.request();
    return result.isGranted;
  }

  /// Called for each prayer.
  Future<void> scheduleAdhanAlarm({
    required String prayerName,
    required DateTime prayerTime,
  }) async {
    // 1. Fetch preferences for this prayer from local DB
    final prefResult = await _preferenceRepository.getPreferenceFor(prayerName);
    final pref = prefResult.getOrElse((_) => _defaultPrefFor(prayerName));

    // 2. Clear any existing alarms/reminders for this prayer first to prevent duplicates
    await cancelAdhanAlarm(prayerName);

    // 3. Schedule the pre-reminder notification (if enabled and set)
    if (pref.preReminderMinutes > 0) {
      final reminderTime = prayerTime.subtract(
        Duration(minutes: pref.preReminderMinutes),
      );
      if (reminderTime.isAfter(DateTime.now())) {
        await _schedulePreReminder(
          prayerName,
          reminderTime,
          pref.preReminderMinutes,
        );
      }
    }

    // 4. Schedule the actual adhan alarm at prayer time
    // Uses alarm package for full-screen / lock-screen delivery
    if (pref.adhanEnabled) {
      final hasExactAlarmPermission = await ensureExactAlarmPermission();
      if (!hasExactAlarmPermission) {
        return;
      }

      final alarmId = _alarmIdForPrayer(prayerName);

      try {
        await Alarm.set(
          alarmSettings: AlarmSettings(
            id: alarmId,
            dateTime: prayerTime,
            assetAudioPath: pref.audioVariant.assetPath.isEmpty
                ? 'assets/audio/adhan/azan1.mp3' // fallback for silent
                : pref.audioVariant.assetPath,
            loopAudio: false,
            vibrate: pref.vibrateEnabled,
            volume: pref.volume,
            fadeDuration: 0.0, // Adhan should start at full volume — no fade-in
            notificationSettings: NotificationSettings(
              title: _arabicPrayerName(prayerName),
              body: _compassionateBody(prayerName),
              stopButton: 'Dismiss',
            ),
            warningNotificationOnKill:
                true, // Android: show notification if process killed
            androidFullScreenIntent:
                true, // Full-screen intent (requires permission)
          ),
        );
      } catch (_) {
        // Keep prayer reminders alive even if the exact alarm cannot be scheduled.
      }
    }
  }

  /// Reschedule alarm after snooze — called by AdhanAudioService.snooze()
  Future<void> scheduleSnooze({
    required String prayerName,
    required Duration snoozeDuration,
  }) async {
    final prefResult = await _preferenceRepository.getPreferenceFor(prayerName);
    final pref = prefResult.getOrElse((_) => _defaultPrefFor(prayerName));

    final snoozeTime = DateTime.now().add(snoozeDuration);
    final alarmId =
        _alarmIdForPrayer(prayerName) + 100; // Offset to avoid ID collision

    try {
      final hasExactAlarmPermission = await ensureExactAlarmPermission();
      if (!hasExactAlarmPermission) return;

      await Alarm.set(
        alarmSettings: AlarmSettings(
          id: alarmId,
          dateTime: snoozeTime,
          assetAudioPath: pref.audioVariant.assetPath.isEmpty
              ? 'assets/audio/adhan/azan1.mp3'
              : pref.audioVariant.assetPath,
          loopAudio: false,
          vibrate: pref.vibrateEnabled,
          volume: pref.volume,
          fadeDuration: 0.0,
          notificationSettings: NotificationSettings(
            title: '${_arabicPrayerName(prayerName)} (Snoozed)',
            body: 'Alarm snoozed for ${snoozeDuration.inMinutes} minutes.',
            stopButton: 'Dismiss',
          ),
          warningNotificationOnKill: true,
          androidFullScreenIntent: true,
        ),
      );
    } catch (_) {
      // Ignore snooze scheduling failures; the current alarm has already stopped.
    }
  }

  Future<void> cancelAdhanAlarm(String prayerName) async {
    await Alarm.stop(_alarmIdForPrayer(prayerName));
    await Alarm.stop(_alarmIdForPrayer(prayerName) + 100); // Cancel snooze too
    await _notifications.cancel(
      _alarmIdForPrayer(prayerName) + 200,
    ); // Pre-reminder
  }

  Future<void> _schedulePreReminder(
    String prayerName,
    DateTime time,
    int minutesBefore,
  ) async {
    final tzTime = tz.TZDateTime.from(time, tz.local);
    await _notifications.zonedSchedule(
      _alarmIdForPrayer(prayerName) + 200, // Offset: pre-reminder range 200+
      'Upcoming: ${_arabicPrayerName(prayerName)}',
      'Time for ${prayerName.toLowerCase()} is in $minutesBefore minutes.',
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'prayer_reminders', // Keep channel aligned
          'Prayer Reminders',
          channelDescription: 'Gentle alerts before prayer time',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: jsonEncode({
        'route': '/dashboard',
        'prayer': prayerName,
        'scheduledAt': time.toUtc().millisecondsSinceEpoch,
      }),
    );
  }

  static int _alarmIdForPrayer(String prayerName) {
    switch (prayerName.toUpperCase()) {
      case 'FAJR':
        return 1001;
      case 'DHUHR':
        return 1002;
      case 'ASR':
        return 1003;
      case 'MAGHRIB':
        return 1004;
      case 'ISHA':
        return 1005;
      default:
        return 1000;
    }
  }

  String _arabicPrayerName(String name) {
    switch (name.toUpperCase()) {
      case 'FAJR':
        return 'صلاة الفجر';
      case 'DHUHR':
        return 'صلاة الظهر';
      case 'ASR':
        return 'صلاة العصر';
      case 'MAGHRIB':
        return 'صلاة المغرب';
      case 'ISHA':
        return 'صلاة العشاء';
      default:
        return 'الصلاة';
    }
  }

  String _compassionateBody(String name) {
    switch (name.toUpperCase()) {
      case 'FAJR':
        return 'A fresh start. Begin your day with Fajr.';
      case 'DHUHR':
        return 'Take a break from your busy day to connect with Dhuhr.';
      case 'ASR':
        return 'Pause and reflect. The time for Asr is here.';
      case 'MAGHRIB':
        return 'A time for gratitude as the sun sets. Maghrib.';
      case 'ISHA':
        return 'End your day with peace and quiet devotion. Isha.';
      default:
        return 'It is time for prayer.';
    }
  }

  AdhanPreference _defaultPrefFor(String prayerName) {
    return AdhanPreference(
      prayerName: prayerName,
      adhanEnabled: true,
      audioVariant: prayerName.toUpperCase() == 'FAJR'
          ? AdhanAudioVariant.fajrStandard
          : AdhanAudioVariant.standard,
      volume: 1.0,
      snoozeDurationMinutes: 5,
      maxSnoozeCount: 2,
      preReminderMinutes: 10,
      vibrateEnabled: true,
    );
  }
}
