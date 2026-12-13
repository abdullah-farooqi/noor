import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  static const int prayerGateStickyNotificationId = 91000;

  /// Per-prayer scheduled-notification IDs (91001–91005).
  /// These are set by [schedulePrayerGateWindowNotification] via zonedSchedule.
  static int _gateWindowNotificationId(String prayerDbValue) {
    return switch (prayerDbValue.toUpperCase()) {
      'FAJR' => 91001,
      'DHUHR' => 91002,
      'ASR' => 91003,
      'MAGHRIB' => 91004,
      'ISHA' => 91005,
      _ => 91000,
    };
  }

  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final NotificationActionHandler _actionHandler;

  bool _isInitialized = false;
  final Map<int, DateTime> _scheduledFireTimes = {};

  NotificationRepositoryImpl(this._notificationsPlugin, this._actionHandler);

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        _actionHandler.handlePayload(response.payload);
      },
    );
    _isInitialized = true;
  }

  @override
  Future<Either<Failure, bool>> checkPermission() async {
    try {
      await _ensureInitialized();
      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final bool? allowed = await androidImplementation
            ?.areNotificationsEnabled();
        return Right(allowed ?? false);
      } else if (Platform.isIOS) {
        final iosImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final permissions = await iosImplementation?.checkPermissions();
        return Right(permissions?.isEnabled ?? false);
      }
      return const Right(true);
    } catch (e) {
      return Left(PermissionFailure('Failed to check permission: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestPermission() async {
    try {
      await _ensureInitialized();
      bool? allowed = false;
      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        allowed = await androidImplementation?.requestNotificationsPermission();
      } else if (Platform.isIOS) {
        final iosImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        allowed = await iosImplementation?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      return Right(allowed ?? false);
    } catch (e) {
      return Left(PermissionFailure('Failed to request permission: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> canScheduleExactAlarms() async {
    try {
      if (!Platform.isAndroid) return const Right(true);
      final allowed = await Permission.scheduleExactAlarm.status;
      return Right(allowed.isGranted);
    } catch (e) {
      return Left(
        PermissionFailure('Failed to check exact alarm permission: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> requestExactAlarmPermission() async {
    try {
      if (!Platform.isAndroid) return const Right(true);
      final allowed = await Permission.scheduleExactAlarm.request();
      return Right(allowed.isGranted);
    } catch (e) {
      return Left(
        PermissionFailure('Failed to request exact alarm permission: $e'),
      );
    }
  }

  /// Longest an unanswered adhan keeps ringing.
  static const Duration adhanTimeout = Duration(minutes: 3);
  static const String adhanStopAction = 'adhan_stop';

  static const String _defaultSound = 'content://settings/system/alarm_alert';

  /// Android fixes a channel's sound at creation, so each sound needs its own.
  static String _adhanChannelId(String sound) => sound.isEmpty
      ? 'adhan_alarm'
      : 'adhan_alarm_${sound.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff)}';

  static AndroidNotificationDetails _adhanDetails(String sound) =>
      AndroidNotificationDetails(
        _adhanChannelId(sound),
        'Adhan',
        channelDescription: 'Rings at prayer time until you stop it',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        // The bundled res/raw adhan files are silent placeholders, so the user
        // picks a sound on the phone instead.
        sound: UriAndroidNotificationSound(
          sound.isEmpty ? _defaultSound : sound,
        ),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        // FLAG_INSISTENT: loop the sound until stopped, swiped or timed out.
        additionalFlags: Int32List.fromList(<int>[4]),
        timeoutAfter: adhanTimeout.inMilliseconds,
        fullScreenIntent: true,
        actions: const [
          AndroidNotificationAction(
            adhanStopAction,
            'Stop adhan',
            cancelNotification: true,
          ),
        ],
      );

  @override
  Future<Either<Failure, void>> scheduleAdhan({
    required int id,
    required PrayerName prayer,
    required DateTime scheduledTime,
    bool exact = true,
    String sound = '',
    bool jumuah = false,
  }) async {
    try {
      await _ensureInitialized();
      final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
      if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) {
        return const Right(null);
      }
      await _notificationsPlugin.zonedSchedule(
        id,
        jumuah
            ? "Jumu'ah · الجمعة"
            : '${prayer.displayName} · ${prayer.arabicName}',
        'It is time to pray.',
        tzTime,
        NotificationDetails(
          android: _adhanDetails(sound),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.alarmClock
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: buildPayload(
          route:
              '/adhan?prayer=${prayer.dbValue}&id=$id'
              '&sound=${Uri.encodeQueryComponent(sound)}'
              '${jumuah ? '&jumuah=1' : ''}',
          scheduledFor: scheduledTime,
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to schedule adhan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> stopAdhan(int id) async {
    try {
      await _ensureInitialized();
      await _notificationsPlugin.cancel(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to stop adhan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> schedulePrayerReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  }) async {
    return _schedule(
      id: id,
      title: 'Time for $prayerName',
      body: body,
      scheduledTime: scheduledTime,
      channelId: 'prayer_reminders',
      channelName: 'Prayer Reminders',
      channelDescription: 'Notifications for daily prayers',
      importance: Importance.max,
      priority: Priority.high,
      exact: exact,
      payload: payload,
    );
  }

  @override
  Future<Either<Failure, void>> scheduleCalendarNotice({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    bool exact = true,
    String? payload,
  }) async {
    return _schedule(
      id: id,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
      channelId: 'islamic_calendar',
      channelName: 'Islamic Calendar',
      channelDescription: 'Friday and Islamic event reminders',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      exact: exact,
      payload: payload,
    );
  }

  @override
  Future<Either<Failure, void>> scheduleQazaReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  }) async {
    return _schedule(
      id: id,
      title: 'Qaza: $prayerName',
      body: body,
      scheduledTime: scheduledTime,
      channelId: 'qaza_reminder',
      channelName: 'Qaza Reminders',
      channelDescription: 'Gentle reminders for assigned make-up prayers',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      exact: exact,
      payload: payload,
    );
  }

  @override
  Future<Either<Failure, void>> scheduleEveningSummary({
    required int id,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  }) async {
    return _schedule(
      id: id,
      title: 'Today with Nūr',
      body: body,
      scheduledTime: scheduledTime,
      channelId: 'evening_summary',
      channelName: 'Evening Summary',
      channelDescription: 'Compassionate end-of-day reflection',
      importance: Importance.low,
      priority: Priority.low,
      exact: exact,
      payload: payload,
    );
  }

  @override
  Future<Either<Failure, void>> scheduleWeeklyReset({
    required int id,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  }) async {
    return _schedule(
      id: id,
      title: 'Fresh week with Nūr',
      body: body,
      scheduledTime: scheduledTime,
      channelId: 'system',
      channelName: 'System',
      channelDescription: 'Weekly grace reset and system messages',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      exact: exact,
      payload: payload,
    );
  }

  Future<Either<Failure, void>> _schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required Importance importance,
    required Priority priority,
    required bool exact,
    String? payload,
  }) async {
    try {
      await _ensureInitialized();
      final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

      if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) {
        return const Right(null);
      }

      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: importance,
        priority: priority,
        playSound: importance != Importance.low,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzTime,
        notificationDetails,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );

      _scheduledFireTimes[id] = scheduledTime;
      _prunePastScheduledTimes();

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to schedule notification: $e'));
    }
  }

  @override
  Future<Either<Failure, DateTime?>> getNextScheduledNotificationTime() async {
    try {
      await _ensureInitialized();
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      final scheduledTimes = <DateTime>[];

      for (final request in pending) {
        final fromPayload = _scheduledTimeFromPendingRequest(request);
        if (fromPayload != null) {
          scheduledTimes.add(fromPayload);
          continue;
        }

        final fromIndex = _scheduledFireTimes[request.id];
        if (fromIndex != null) {
          scheduledTimes.add(fromIndex);
        }
      }

      final upcoming =
          scheduledTimes.where((time) => time.isAfter(DateTime.now())).toList()
            ..sort();

      if (upcoming.isEmpty) return const Right(null);
      return Right(upcoming.first);
    } catch (e) {
      return Left(CacheFailure('Failed to read pending notifications: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAllReminders() async {
    try {
      await _ensureInitialized();
      // Only what has not fired yet: cancelAll() would cut off a ringing adhan
      // when a background job reschedules.
      for (final r
          in await _notificationsPlugin.pendingNotificationRequests()) {
        await _notificationsPlugin.cancel(r.id);
      }
      await cancelPrayerGateStickyReminder();
      _scheduledFireTimes.clear();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to cancel reminders: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> showPrayerGateStickyReminder({
    required String prayerName,
    required String prayerDbValue,
  }) async {
    try {
      await _ensureInitialized();

      const androidDetails = AndroidNotificationDetails(
        'prayer_gate_sticky',
        'Prayer Gate Reminders',
        channelDescription:
            'Keeps a gentle prayer reminder visible during open windows',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        category: AndroidNotificationCategory.reminder,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
        interruptionLevel: InterruptionLevel.timeSensitive,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        prayerGateStickyNotificationId,
        '$prayerName prayer window open',
        'Take a moment to log your prayer when you are ready.',
        notificationDetails,
        payload: buildPayload(route: '/prayer-gate', prayer: prayerDbValue),
      );

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to show prayer gate reminder: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> schedulePrayerGateWindowNotification({
    required String prayerName,
    required String prayerDbValue,
    required DateTime windowStart,
    required DateTime windowEnd,
  }) async {
    try {
      await _ensureInitialized();

      // Cancel any existing scheduled notification for this prayer first.
      final notifId = _gateWindowNotificationId(prayerDbValue);
      await _notificationsPlugin.cancel(notifId);

      final tzStart = tz.TZDateTime.from(windowStart, tz.local);
      if (tzStart.isBefore(tz.TZDateTime.now(tz.local))) {
        return const Right(
          null,
        ); // Window already started — reactive path handles it.
      }

      const androidDetails = AndroidNotificationDetails(
        'prayer_gate_sticky',
        'Prayer Gate Reminders',
        channelDescription:
            'Keeps a gentle prayer reminder visible during open windows',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        category: AndroidNotificationCategory.reminder,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
        interruptionLevel: InterruptionLevel.timeSensitive,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        notifId,
        '$prayerName prayer window open',
        'Take a moment to log your prayer when you are ready.',
        tzStart,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: buildPayload(
          route: '/prayer-gate',
          prayer: prayerDbValue,
          scheduledFor: windowStart,
        ),
      );

      _scheduledFireTimes[notifId] = windowStart;
      return const Right(null);
    } catch (e) {
      return Left(
        CacheFailure('Failed to schedule prayer gate notification: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> cancelPrayerGateStickyReminder() async {
    try {
      await _ensureInitialized();
      // Cancel the reactive sticky (91000) AND all pre-scheduled per-prayer
      // notifications (91001–91005) scheduled via schedulePrayerGateWindowNotification.
      // Using only 91000 would leave per-prayer notifications stuck as ongoing.
      await _notificationsPlugin.cancel(prayerGateStickyNotificationId);
      for (final prayer in ['FAJR', 'DHUHR', 'ASR', 'MAGHRIB', 'ISHA']) {
        await _notificationsPlugin.cancel(_gateWindowNotificationId(prayer));
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to cancel prayer gate reminder: $e'));
    }
  }

  static String buildPayload({
    String route = '/dashboard',
    String? prayer,
    DateTime? scheduledFor,
  }) {
    return jsonEncode({
      'route': route,
      if (prayer != null) 'prayer': prayer,
      if (scheduledFor != null)
        'scheduledAt': scheduledFor.toUtc().millisecondsSinceEpoch,
    });
  }

  DateTime? _scheduledTimeFromPendingRequest(
    PendingNotificationRequest request,
  ) {
    if (request.payload == null || request.payload!.isEmpty) return null;

    try {
      final decoded = jsonDecode(request.payload!) as Map<String, dynamic>;
      final scheduledAt = decoded['scheduledAt'];
      if (scheduledAt is int) {
        return DateTime.fromMillisecondsSinceEpoch(
          scheduledAt,
          isUtc: true,
        ).toLocal();
      }
      if (scheduledAt is String) {
        return DateTime.fromMillisecondsSinceEpoch(
          int.parse(scheduledAt),
          isUtc: true,
        ).toLocal();
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  void _prunePastScheduledTimes() {
    final now = DateTime.now();
    _scheduledFireTimes.removeWhere((_, time) => !time.isAfter(now));
  }
}
