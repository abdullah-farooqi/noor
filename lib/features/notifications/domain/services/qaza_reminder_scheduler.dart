import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

@lazySingleton
class QazaReminderScheduler {
  final NotificationRepository _notificationRepository;
  final PrayerRepository _prayerRepository;

  QazaReminderScheduler(
    this._notificationRepository,
    this._prayerRepository,
  );

  Future<Either<Failure, void>> scheduleQazaReminders(
    SettingsEntity settings,
  ) async {
    if (!settings.notificationsEnabled || !settings.enableQazaReminders) {
      return const Right(null);
    }

    final planResult = await _prayerRepository.getDailyPlan(DateTime.now());
    return planResult.fold(Left.new, (plan) async {
      final now = DateTime.now();
      final morning = DateTime(now.year, now.month, now.day, 8, 0);

      for (final item in plan.qazaItems) {
        if (item.status == QazaStatus.completed) continue;
        final scheduledTime = morning.isAfter(now)
            ? morning
            : now.add(const Duration(minutes: 5));

        final result = await _notificationRepository.scheduleQazaReminder(
          id: _qazaNotificationId(item.id ?? 0),
          prayerName: item.prayerName.displayName,
          scheduledTime: scheduledTime,
          body:
              "You have a make-up prayer on today's plan. One step at a time.",
          exact: settings.exactAlarmPermitted,
          payload: NotificationRepositoryImpl.buildPayload(
            prayer: item.prayerName.dbValue,
            scheduledFor: scheduledTime,
          ),
        );
        if (result.isLeft()) return result;
      }
      return const Right(null);
    });
  }

  int _qazaNotificationId(int qazaId) => 900000 + qazaId;
}
