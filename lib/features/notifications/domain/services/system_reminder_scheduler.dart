import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class SystemReminderScheduler {
  static const int scheduleAheadDays = 6;

  final NotificationRepository _notificationRepository;

  SystemReminderScheduler(this._notificationRepository);

  Future<Either<Failure, void>> scheduleEveningSummaries(
    SettingsEntity settings,
  ) async {
    if (!settings.notificationsEnabled) return const Right(null);

    final now = DateTime.now();
    for (var dayOffset = 0; dayOffset < scheduleAheadDays; dayOffset++) {
      final date = now.add(Duration(days: dayOffset));
      final summaryTime = DateTime(date.year, date.month, date.day, 21, 0);
      if (summaryTime.isBefore(now)) continue;

      final result = await _notificationRepository.scheduleEveningSummary(
        id: _eveningNotificationId(date),
        scheduledTime: summaryTime,
        body:
            'Today: You took a step forward. One prayer at a time. See you tomorrow.',
        exact: settings.exactAlarmPermitted,
        payload: NotificationRepositoryImpl.buildPayload(
          scheduledFor: summaryTime,
        ),
      );
      if (result.isLeft()) return result;
    }
    return const Right(null);
  }

  Future<Either<Failure, void>> scheduleWeeklyReset(
    SettingsEntity settings,
  ) async {
    if (!settings.notificationsEnabled) return const Right(null);

    final now = DateTime.now();
    var daysUntilSunday = (DateTime.sunday - now.weekday) % 7;
    if (daysUntilSunday == 0 && now.hour >= 9) {
      daysUntilSunday = 7;
    }
    final sunday = now.add(Duration(days: daysUntilSunday));
    final resetTime = DateTime(sunday.year, sunday.month, sunday.day, 9, 0);
    if (resetTime.isBefore(now)) return const Right(null);

    return _notificationRepository.scheduleWeeklyReset(
      id: _weeklyResetNotificationId(resetTime),
      scheduledTime: resetTime,
      body: "New week, fresh start. Last week doesn't define this one.",
      exact: settings.exactAlarmPermitted,
      payload: NotificationRepositoryImpl.buildPayload(
        scheduledFor: resetTime,
      ),
    );
  }

  int _eveningNotificationId(DateTime date) {
    final epochDay = date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return 800000 + epochDay;
  }

  int _weeklyResetNotificationId(DateTime date) {
    final epochDay = date.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return 700000 + epochDay;
  }
}
