import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/adhan_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/notifications/domain/services/qaza_reminder_scheduler.dart';
import 'package:noor/features/notifications/domain/services/system_reminder_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

class MockAdhanReminderScheduler extends Mock
    implements AdhanReminderScheduler {}

class MockQazaReminderScheduler extends Mock implements QazaReminderScheduler {}

class MockSystemReminderScheduler extends Mock
    implements SystemReminderScheduler {}

void main() {
  late MockNotificationRepository notificationRepository;
  late MockAdhanReminderScheduler adhanReminderScheduler;
  late MockQazaReminderScheduler qazaReminderScheduler;
  late MockSystemReminderScheduler systemReminderScheduler;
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
    service = NotificationSchedulerService(
      notificationRepository,
      adhanReminderScheduler,
      qazaReminderScheduler,
      systemReminderScheduler,
    );

    when(
      () => adhanReminderScheduler.checkTimes(),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => adhanReminderScheduler.schedulePrayerReminders(
        settings,
        cancelExisting: any(named: 'cancelExisting'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => qazaReminderScheduler.scheduleQazaReminders(settings),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => systemReminderScheduler.scheduleEveningSummaries(settings),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => systemReminderScheduler.scheduleWeeklyReset(settings),
    ).thenAnswer((_) async => const Right(null));

    when(
      () => notificationRepository.cancelAllReminders(keepSnoozes: true),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => notificationRepository.checkPermission(),
    ).thenAnswer((_) async => const Right(true));
    when(
      () => notificationRepository.canScheduleExactAlarms(),
    ).thenAnswer((_) async => const Right(true));
    when(
      () => notificationRepository.requestExactAlarmPermission(),
    ).thenAnswer((_) async => const Right(true));
  });

  test(
    'scheduleAllReminders schedules prayer, qaza, evening, and weekly',
    () async {
      final result = await service.scheduleAllReminders(settings);

      expect(result.isRight(), true);
      verify(
        () => notificationRepository.cancelAllReminders(keepSnoozes: true),
      ).called(1);
      verify(
        () => adhanReminderScheduler.schedulePrayerReminders(
          settings,
          cancelExisting: false,
        ),
      ).called(1);
      verify(
        () => qazaReminderScheduler.scheduleQazaReminders(settings),
      ).called(1);
      verify(
        () => systemReminderScheduler.scheduleEveningSummaries(settings),
      ).called(1);
      verify(
        () => systemReminderScheduler.scheduleWeeklyReset(settings),
      ).called(1);
    },
  );

  test('configureNotifications disables when permission denied', () async {
    when(
      () => notificationRepository.requestPermission(),
    ).thenAnswer((_) async => const Right(false));
    when(
      () => notificationRepository.cancelAllReminders(),
    ).thenAnswer((_) async => const Right(null));

    final result = await service.configureNotifications(
      settings,
      requestPermission: true,
    );

    expect(result.isRight(), true);
    final updated = result.getOrElse((_) => throw Exception());
    expect(updated.notificationsEnabled, false);
  });

  test('a background check never switches notifications off', () async {
    when(
      () => notificationRepository.checkPermission(),
    ).thenAnswer((_) async => const Right(false));

    final result = await service.configureNotifications(
      settings,
      requestPermission: false,
    );

    expect(
      result.getOrElse((_) => throw Exception()).notificationsEnabled,
      true,
    );
    verifyNever(
      () => notificationRepository.cancelAllReminders(keepSnoozes: true),
    );
  });

  test('nothing is cancelled when today has no prayer times', () async {
    when(
      () => adhanReminderScheduler.checkTimes(),
    ).thenAnswer((_) async => const Left(CacheFailure('offline')));

    final result = await service.scheduleAllReminders(settings);

    expect(result.isLeft(), true);
    verifyNever(
      () => notificationRepository.cancelAllReminders(keepSnoozes: true),
    );
  });
}
