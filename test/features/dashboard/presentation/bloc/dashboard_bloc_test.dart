import 'package:noor/core/errors/failures.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/entities/daily_plan.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';

import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

class MockPrayerRepository extends Mock implements PrayerRepository {}

class MockPrayerTimesRepository extends Mock implements PrayerTimesRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockAppMaintenanceService extends Mock implements AppMaintenanceService {}

class MockNotificationScheduler extends Mock
    implements NotificationSchedulerService {}

void main() {
  late MockPrayerRepository prayerRepository;
  late MockPrayerTimesRepository prayerTimesRepository;
  late MockSettingsRepository settingsRepository;
  late MockAppMaintenanceService appMaintenanceService;
  late MockNotificationScheduler notificationScheduler;
  late DashboardBloc bloc;

  final settings = SettingsEntity(
    city: 'Karachi',
    onboardingComplete: true,
    batteryWhitelistConfirmed: false,
  );

  setUp(() {
    prayerRepository = MockPrayerRepository();
    prayerTimesRepository = MockPrayerTimesRepository();
    settingsRepository = MockSettingsRepository();
    appMaintenanceService = MockAppMaintenanceService();
    notificationScheduler = MockNotificationScheduler();

    bloc = DashboardBloc(
      prayerRepository,
      prayerTimesRepository,
      settingsRepository,
      appMaintenanceService,
      notificationScheduler,
    );

    registerFallbackValue(settings);
    registerFallbackValue(DateTime(2024));
    registerFallbackValue(PrayerName.fajr);
    registerFallbackValue(PrayerStatus.prayedOnTime);
    registerFallbackValue(LogMethod.manual);
    when(
      () => notificationScheduler.cancelCheckIn(any()),
    ).thenAnswer((_) async {});
  });

  tearDown(() => bloc.close());

  blocTest<DashboardBloc, DashboardState>(
    'ResetWeeklyStatsEvent hides banner and updates settings',
    build: () {
      when(
        () => settingsRepository.saveSettings(any()),
      ).thenAnswer((_) async => const Right(null));
      when(
        () => prayerRepository.getWeeklySummary(),
      ).thenAnswer((_) async => const Right([]));
      return bloc;
    },
    seed: () => DashboardState(
      status: DashboardStatus.success,
      settings: settings,
      showResetBanner: true,
    ),
    act: (b) => b.add(ResetWeeklyStatsEvent()),
    verify: (b) {
      verify(() => settingsRepository.saveSettings(any())).called(1);
      expect(b.state.showResetBanner, false);
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'LogPrayerEvent calls repository',
    build: () {
      when(
        () => prayerRepository.logPrayer(
          prayerName: any(named: 'prayerName'),
          status: any(named: 'status'),
          method: any(named: 'method'),
        ),
      ).thenAnswer(
        (_) async => Right(
          PrayerEntry(
            id: 1,
            prayerName: PrayerName.fajr,
            date: 1,
            status: PrayerStatus.prayedOnTime,
            method: LogMethod.manual,
          ),
        ),
      );
      when(
        () => prayerRepository.getWeeklySummary(),
      ).thenAnswer((_) async => const Right([]));
      when(() => prayerRepository.getDailyPlan(any())).thenAnswer(
        (_) async => const Right(
          DailyPlan(qazaItems: [], totalItems: 5, completedItems: 1),
        ),
      );
      return bloc;
    },
    seed: () =>
        DashboardState(status: DashboardStatus.success, settings: settings),
    act: (b) => b.add(
      LogPrayerEvent(
        prayerName: PrayerName.fajr,
        status: PrayerStatus.prayedOnTime,
      ),
    ),
    verify: (_) {
      verify(
        () => prayerRepository.logPrayer(
          prayerName: PrayerName.fajr,
          status: PrayerStatus.prayedOnTime,
          method: LogMethod.manual,
        ),
      ).called(1);
    },
  );

  blocTest<DashboardBloc, DashboardState>(
    'DismissBatteryBannerEvent persists confirmation',
    build: () {
      when(
        () => settingsRepository.saveSettings(any()),
      ).thenAnswer((_) async => const Right(null));
      return bloc;
    },
    seed: () => DashboardState(
      status: DashboardStatus.success,
      settings: settings,
      showBatteryBanner: true,
    ),
    act: (b) => b.add(DismissBatteryBannerEvent()),
    expect: () => [
      predicate<DashboardState>((s) => s.showBatteryBanner == false),
    ],
  );

  test('before Fajr, last night is shown and logged as yesterday', () async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    PrayerTimesEntity times(DateTime day, DateTime at) => PrayerTimesEntity(
      date: localEpochDay(day),
      fajr: at,
      dhuhr: at,
      asr: at,
      maghrib: at,
      isha: at,
    );
    final soon = now.add(const Duration(hours: 1));
    final earlier = now.subtract(const Duration(hours: 5));
    when(
      () => appMaintenanceService.runAppOpenMaintenance(),
    ).thenAnswer((_) async => const Left(CacheFailure('not under test')));
    when(() => settingsRepository.getSettings()).thenAnswer(
      (_) async => Right(
        settings.copyWith(createdAt: now.subtract(const Duration(days: 3))),
      ),
    );
    when(() => prayerTimesRepository.getPrayerTimesForDay(any())).thenAnswer((
      invocation,
    ) async {
      final day = invocation.positionalArguments.first as DateTime;
      return Right(
        day.day == now.day ? times(now, soon) : times(yesterday, earlier),
      );
    });
    when(
      () => prayerRepository.ensureTodaysPrayersExist(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => prayerRepository.watchTodaysPrayers(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => prayerRepository.getDailyPlan(any()),
    ).thenAnswer((_) async => const Left(CacheFailure('no plan')));
    when(
      () => prayerRepository.getWeeklySummary(),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => prayerRepository.logPrayer(
        prayerName: any(named: 'prayerName'),
        status: any(named: 'status'),
        method: any(named: 'method'),
        forDay: any(named: 'forDay'),
      ),
    ).thenAnswer((_) async => const Left(CacheFailure('stop here')));

    bloc.add(LoadDashboard());
    await bloc.stream.firstWhere((s) => s.status == DashboardStatus.success);
    bloc.add(
      LogPrayerEvent(
        prayerName: PrayerName.isha,
        status: PrayerStatus.prayedOnTime,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    verify(() => prayerRepository.watchTodaysPrayers(yesterday)).called(1);
    verify(
      () => prayerRepository.logPrayer(
        prayerName: PrayerName.isha,
        status: PrayerStatus.prayedOnTime,
        method: LogMethod.manual,
        forDay: yesterday,
      ),
    ).called(1);
  });
}
