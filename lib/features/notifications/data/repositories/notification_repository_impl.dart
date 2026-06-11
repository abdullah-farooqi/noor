import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  final FlutterLocalNotificationsPlugin _notificationsPlugin;

  /// Track whether plugin initialization has completed.
  bool _isInitialized = false;

  NotificationRepositoryImpl(this._notificationsPlugin);

  /// Lazily initialize the plugin on first use.
  /// Guarded so that concurrent calls don't double-initialize.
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
        // Handle notification tap if needed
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
        final bool? allowed = await iosImplementation?.requestPermissions(
          alert: false,
          badge: false,
          sound: false,
        );
        return Right(allowed ?? false);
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
      await _ensureInitialized();
      if (!Platform.isAndroid) return const Right(true);

      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final allowed = await androidImplementation
          ?.canScheduleExactNotifications();
      return Right(allowed ?? false);
    } catch (e) {
      return Left(
        PermissionFailure('Failed to check exact alarm permission: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> requestExactAlarmPermission() async {
    try {
      await _ensureInitialized();
      if (!Platform.isAndroid) return const Right(true);

      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final allowed = await androidImplementation
          ?.requestExactAlarmsPermission();
      return Right(allowed ?? false);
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
  }) async {
    try {
      await _ensureInitialized();
      final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

      // Don't schedule if time is in the past
      if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) {
        return const Right(null);
      }

      const androidDetails = AndroidNotificationDetails(
        'prayer_reminders',
        'Prayer Reminders',
        channelDescription: 'Notifications for daily prayers',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        'Time for $prayerName',
        body,
        tzTime,
        notificationDetails,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to schedule reminder: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAllReminders() async {
    try {
      await _ensureInitialized();
      await _notificationsPlugin.cancelAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to cancel reminders: $e'));
    }
  }
}
