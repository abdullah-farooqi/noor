import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationRepositoryImpl() {
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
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
  }

  @override
  Future<Either<Failure, bool>> checkPermission() async {
    try {
      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        final bool? allowed = await androidImplementation?.areNotificationsEnabled();
        return Right(allowed ?? false);
      } else if (Platform.isIOS) {
        final iosImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        // Check permissions or request alert/sound/badge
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
      bool? allowed = false;
      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        allowed = await androidImplementation?.requestNotificationsPermission();
      } else if (Platform.isIOS) {
        final iosImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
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
  Future<Either<Failure, void>> schedulePrayerReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
  }) async {
    try {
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
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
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
      await _notificationsPlugin.cancelAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to cancel reminders: $e'));
    }
  }
}
