import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

class MockPrayerRepository extends Mock implements PrayerRepository {}

class MockPrayerTimesRepository extends Mock
    implements PrayerTimesRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockAppMaintenanceService extends Mock implements AppMaintenanceService {}

class MockNotificationScheduler extends Mock
    implements NotificationSchedulerService {}

class MockBackgroundTaskService extends Mock implements BackgroundTaskService {}

void main() {
  late MockPrayerRepository prayerRepository;
  late MockPrayerTimesRepository prayerTimesRepository;
  late MockSettingsRepository settingsRepository;
  late MockAppMaintenanceService appMaintenanceService;
  late MockNotificationScheduler notificationScheduler;
  late MockBackgroundTaskService backgroundTaskService;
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
    backgroundTaskService = MockBackgroundTaskService();

    bloc = DashboardBloc(
      prayerRepository,
      prayerTimesRepository,
      settingsRepository,
      appMaintenanceService,
      notificationScheduler,
      backgroundTaskService,
    );

    registerFallbackValue(settings);
    registerFallbackValue(PrayerName.fajr);
    registerFallbackValue(PrayerStatus.prayedOnTime);
    registerFallbackValue(LogMethod.manual);
  });

  tearDown(() => bloc.close());

  blocTest<DashboardBloc, DashboardState>(
    'ResetWeeklyStatsEvent hides banner and updates settings',
    build: () {
      when(() => settingsRepository.saveSettings(any())).thenAnswer(
        (_) async => const Right(null),
      );
      when(() => prayerRepository.getWeeklySummary()).thenAnswer(
        (_) async => const Right([]),
      );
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
      when(() => prayerRepository.getWeeklySummary()).thenAnswer(
        (_) async => const Right([]),
      );
      return bloc;
    },
    seed: () => DashboardState(
      status: DashboardStatus.success,
      settings: settings,
    ),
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
      when(() => settingsRepository.saveSettings(any())).thenAnswer(
        (_) async => const Right(null),
      );
      return bloc;
    },
    seed: () => DashboardState(
      status: DashboardStatus.success,
      settings: settings,
      showBatteryBanner: true,
    ),
    act: (b) => b.add(DismissBatteryBannerEvent()),
    expect: () => [
      predicate<DashboardState>(
        (s) => s.showBatteryBanner == false,
      ),
    ],
  );
}
