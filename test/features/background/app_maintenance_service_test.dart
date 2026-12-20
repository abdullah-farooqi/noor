import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

class MockPrayerRepository extends Mock implements PrayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockNotificationScheduler extends Mock
    implements NotificationSchedulerService {}

class MockPrayerGateAlarmScheduler extends Mock
    implements PrayerGateAlarmScheduler {}

class MockBackgroundTaskService extends Mock implements BackgroundTaskService {}

class MockPrayerTimesRepository extends Mock implements PrayerTimesRepository {}

void main() {
  late MockPrayerRepository prayerRepository;
  late MockSettingsRepository settingsRepository;
  late MockNotificationScheduler notificationScheduler;
  late MockPrayerGateAlarmScheduler prayerGateAlarmScheduler;
  late MockBackgroundTaskService backgroundTaskService;
  late MockPrayerTimesRepository prayerTimesRepository;
  late AppMaintenanceService service;

  final settings = SettingsEntity(
    city: 'Karachi',
    onboardingComplete: true,
    notificationsEnabled: true,
  );

  setUp(() {
    prayerRepository = MockPrayerRepository();
    settingsRepository = MockSettingsRepository();
    notificationScheduler = MockNotificationScheduler();
    prayerGateAlarmScheduler = MockPrayerGateAlarmScheduler();
    backgroundTaskService = MockBackgroundTaskService();
    prayerTimesRepository = MockPrayerTimesRepository();

    // Stub scheduleUpcomingWindows so tests that hit maintenance paths don't fail.
    when(
      () => prayerGateAlarmScheduler.scheduleUpcomingWindows(),
    ).thenAnswer((_) async {});
    service = AppMaintenanceService(
      prayerRepository,
      settingsRepository,
      notificationScheduler,
      prayerGateAlarmScheduler,
      backgroundTaskService,
      prayerTimesRepository,
    );
    registerFallbackValue(settings);
    registerFallbackValue(DateTime(2026));
  });

  test(
    'runAutoMarkMaintenance only auto-marks and skips notifications',
    () async {
      when(
        () => settingsRepository.getSettings(),
      ).thenAnswer((_) async => Right(settings));
      when(
        () => prayerRepository.autoMarkMissed(
          any(),
          prayers: any(named: 'prayers'),
        ),
      ).thenAnswer((_) async => const Right(null));
      // No times: today and yesterday must be left alone.
      when(
        () => prayerTimesRepository.getPrayerTimesForDay(any()),
      ).thenAnswer((_) async => const Left(CacheFailure('offline')));

      final result = await service.runAutoMarkMaintenance();

      expect(result.isRight(), true);
      verify(
        () => prayerRepository.autoMarkMissed(
          any(),
          prayers: any(named: 'prayers'),
        ),
      ).called(6);
      verifyNever(
        () => notificationScheduler.configureNotifications(
          any(),
          requestPermission: any(named: 'requestPermission'),
        ),
      );
    },
  );

  test('a prayer is marked missed as soon as its window closes', () async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    // Today's Fajr window has closed; the later ones have not.
    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => Right(settings.copyWith(createdAt: today)));
    when(() => prayerTimesRepository.getPrayerTimesForDay(any())).thenAnswer((
      invocation,
    ) async {
      final day = DateUtils.dateOnly(
        invocation.positionalArguments.first as DateTime,
      );
      final later = now.add(const Duration(hours: 1));
      return Right(
        PrayerTimesEntity(
          date: localEpochDay(day),
          fajr: today,
          dhuhr: now.subtract(const Duration(seconds: 1)),
          asr: later,
          maghrib: later,
          isha: later,
        ),
      );
    });
    when(
      () => prayerRepository.autoMarkMissed(
        any(),
        prayers: any(named: 'prayers'),
      ),
    ).thenAnswer((_) async => const Right(null));

    await service.runAutoMarkMaintenance();

    verify(
      () => prayerRepository.autoMarkMissed(today, prayers: {PrayerName.fajr}),
    ).called(1);
  });

  test('runDailyPlanMaintenance assigns qaza for today', () async {
    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => Right(settings));
    when(
      () => prayerRepository.assignQazaToToday(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => notificationScheduler.scheduleQazaReminders(any()),
    ).thenAnswer((_) async => const Right(null));

    final result = await service.runDailyPlanMaintenance();

    expect(result.isRight(), true);
    verify(() => prayerRepository.assignQazaToToday(1)).called(1);
    verify(
      () => notificationScheduler.scheduleQazaReminders(settings),
    ).called(1);
  });
}
