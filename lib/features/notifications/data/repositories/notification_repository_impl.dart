import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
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

      for (final time in _scheduledFireTimes.values) {
        scheduledTimes.add(time);
      }

      final upcoming = scheduledTimes
          .where((time) => time.isAfter(DateTime.now()))
          .toList()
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
      await _notificationsPlugin.cancelAll();
      _scheduledFireTimes.clear();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to cancel reminders: $e'));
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

  DateTime? _scheduledTimeFromPendingRequest(PendingNotificationRequest request) {
    if (request.payload == null || request.payload!.isEmpty) return null;

    try {
      final decoded = jsonDecode(request.payload!) as Map<String, dynamic>;
      final scheduledAt = decoded['scheduledAt'];
      if (scheduledAt is int) {
        return DateTime.fromMillisecondsSinceEpoch(scheduledAt, isUtc: true)
            .toLocal();
      }
      if (scheduledAt is String) {
        return DateTime.fromMillisecondsSinceEpoch(int.parse(scheduledAt),
                isUtc: true)
            .toLocal();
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
