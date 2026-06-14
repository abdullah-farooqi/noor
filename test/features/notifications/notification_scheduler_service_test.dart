import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/services/adhan_alarm_scheduler.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/adhan_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/notifications/domain/services/qaza_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/system_reminder_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

class MockAdhanAlarmScheduler extends Mock implements AdhanAlarmScheduler {}

class MockAdhanReminderScheduler extends Mock implements AdhanReminderScheduler {}

class MockQazaReminderScheduler extends Mock implements QazaReminderScheduler {}

class MockSystemReminderScheduler extends Mock
    implements SystemReminderScheduler {}

void main() {
  late MockNotificationRepository notificationRepository;
  late MockAdhanReminderScheduler adhanReminderScheduler;
  late MockQazaReminderScheduler qazaReminderScheduler;
  late MockSystemReminderScheduler systemReminderScheduler;
  late MockAdhanAlarmScheduler adhanAlarmScheduler;
  late NotificationSchedulerService service;

  final settings = SettingsEntity(
    city: 'Karachi',
    notificationsEnabled: true,
    exactAlarmPermitted: true,
    onboardingComplete: true,
  );

  setUp(() {
    notificationRepository = MockNotificationRepository();
    adhanReminderScheduler = MockAdhanReminderScheduler();
    qazaReminderScheduler = MockQazaReminderScheduler();
    systemReminderScheduler = MockSystemReminderScheduler();
    adhanAlarmScheduler = MockAdhanAlarmScheduler();
    service = NotificationSchedulerService(
      notificationRepository,
      adhanReminderScheduler,
      qazaReminderScheduler,
      systemReminderScheduler,
      adhanAlarmScheduler,
    );

    when(() => adhanAlarmScheduler.cancelAdhanAlarm(any())).thenAnswer(
      (_) async {},
    );
    when(
      () => adhanReminderScheduler.schedulePrayerReminders(
        settings,
        cancelExisting: any(named: 'cancelExisting'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(() => qazaReminderScheduler.scheduleQazaReminders(settings)).thenAnswer(
      (_) async => const Right(null),
    );
    when(
      () => systemReminderScheduler.scheduleEveningSummaries(settings),
    ).thenAnswer((_) async => const Right(null));
    when(() => systemReminderScheduler.scheduleWeeklyReset(settings)).thenAnswer(
      (_) async => const Right(null),
    );

    when(() => notificationRepository.cancelAllReminders()).thenAnswer(
      (_) async => const Right(null),
    );
    when(() => notificationRepository.checkPermission()).thenAnswer(
      (_) async => const Right(true),
    );
    when(() => notificationRepository.canScheduleExactAlarms()).thenAnswer(
      (_) async => const Right(true),
    );
    when(() => adhanAlarmScheduler.ensureExactAlarmPermission()).thenAnswer(
      (_) async => true,
    );
    when(() => notificationRepository.requestExactAlarmPermission()).thenAnswer(
      (_) async => const Right(true),
    );
  });

  test('scheduleAllReminders schedules prayer, qaza, evening, and weekly', () async {
    final result = await service.scheduleAllReminders(settings);

    expect(result.isRight(), true);
    verify(() => notificationRepository.cancelAllReminders()).called(1);
    verify(
      () => adhanReminderScheduler.schedulePrayerReminders(
        settings,
        cancelExisting: false,
      ),
    ).called(1);
    verify(() => qazaReminderScheduler.scheduleQazaReminders(settings)).called(1);
    verify(
      () => systemReminderScheduler.scheduleEveningSummaries(settings),
    ).called(1);
    verify(() => systemReminderScheduler.scheduleWeeklyReset(settings)).called(1);
  });

  test('configureNotifications disables when permission denied', () async {
    when(() => notificationRepository.requestPermission()).thenAnswer(
      (_) async => const Right(false),
    );
    when(() => notificationRepository.cancelAllReminders()).thenAnswer(
      (_) async => const Right(null),
    );

    final result = await service.configureNotifications(
      settings,
      requestPermission: true,
    );

    expect(result.isRight(), true);
    final updated = result.getOrElse((_) => throw Exception());
    expect(updated.notificationsEnabled, false);
  });
}
