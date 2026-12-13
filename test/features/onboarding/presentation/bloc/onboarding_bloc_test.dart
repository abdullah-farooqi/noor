import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/auth/data/datasources/firebase_auth_datasource.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockQazaRepository extends Mock implements QazaRepository {}

class MockPrayerRepository extends Mock implements PrayerRepository {}

class MockPrayerTimesRepository extends Mock
    implements PrayerTimesRepository {}

class MockNotificationScheduler extends Mock
    implements NotificationSchedulerService {}

class MockBackgroundTaskService extends Mock implements BackgroundTaskService {}

class MockFirebaseAuthDatasource extends Mock implements FirebaseAuthDatasource {}

void main() {
  late MockSettingsRepository settingsRepository;
  late MockQazaRepository qazaRepository;
  late MockPrayerRepository prayerRepository;
  late MockPrayerTimesRepository prayerTimesRepository;
  late MockNotificationScheduler notificationScheduler;
  late MockBackgroundTaskService backgroundTaskService;
  late MockFirebaseAuthDatasource firebaseAuthDatasource;
  late OnboardingBloc bloc;

  final baseSettings = SettingsEntity(
    city: 'Karachi',
    onboardingComplete: true,
    notificationsEnabled: false,
  );

  final prayerTimes = PrayerTimesEntity(
    date: 1,
    fajr: DateTime(2026, 6, 12, 5),
    dhuhr: DateTime(2026, 6, 12, 12),
    asr: DateTime(2026, 6, 12, 16),
    maghrib: DateTime(2026, 6, 12, 19),
    isha: DateTime(2026, 6, 12, 21),
  );

  setUp(() {
    settingsRepository = MockSettingsRepository();
    qazaRepository = MockQazaRepository();
    prayerRepository = MockPrayerRepository();
    prayerTimesRepository = MockPrayerTimesRepository();
    notificationScheduler = MockNotificationScheduler();
    backgroundTaskService = MockBackgroundTaskService();
    firebaseAuthDatasource = MockFirebaseAuthDatasource();

    bloc = OnboardingBloc(
      settingsRepository,
      qazaRepository,
      prayerRepository,
      prayerTimesRepository,
      notificationScheduler,
      backgroundTaskService,
      firebaseAuthDatasource,
    );

    registerFallbackValue(baseSettings);
    registerFallbackValue(PrayerName.fajr);
  });

  void stubCommonSubmitSuccess() {
    when(() => settingsRepository.saveSettings(any())).thenAnswer(
      (_) async => const Right(null),
    );
    when(() => settingsRepository.saveOnboardingSetup(any())).thenAnswer(
      (_) async => const Right(null),
    );
    when(() => prayerRepository.assignQazaToToday(any())).thenAnswer(
      (_) async => const Right(null),
    );
    when(
      () => prayerTimesRepository.getPrayerTimesForDay(any()),
    ).thenAnswer((_) async => Right(prayerTimes));
    when(() => backgroundTaskService.scheduleDailyPlanAtFajr(any())).thenAnswer(
      (_) async {},
    );
  }

  blocTest<OnboardingBloc, OnboardingState>(
    'submit with notifications disabled saves without scheduler',
    build: () {
      stubCommonSubmitSuccess();
      return bloc;
    },
    seed: () => const OnboardingState(
      city: 'Karachi',
      notificationsEnabled: false,
    ),
    act: (b) => b.add(OnboardingSubmit()),
    expect: () => [
      predicate<OnboardingState>(
        (s) => s.status == OnboardingStatus.loading,
      ),
      predicate<OnboardingState>(
        (s) => s.status == OnboardingStatus.success,
      ),
    ],
    verify: (_) {
      verify(() => settingsRepository.saveOnboardingSetup(any())).called(1);
      verify(() => settingsRepository.saveSettings(any())).called(1);
      verifyNever(
        () => notificationScheduler.configureNotifications(
          any(),
          requestPermission: any(named: 'requestPermission'),
        ),
      );
      verifyNever(() => settingsRepository.setOnboardingComplete(true));
    },
  );

  blocTest<OnboardingBloc, OnboardingState>(
    'submit degrades gracefully when notification permission denied',
    build: () {
      stubCommonSubmitSuccess();
      when(
        () => notificationScheduler.configureNotifications(
          any(),
          requestPermission: true,
        ),
      ).thenAnswer(
        (_) async => Right(
          baseSettings.copyWith(
            city: 'Karachi',
            notificationsEnabled: false,
          ),
        ),
      );
      return bloc;
    },
    seed: () => const OnboardingState(
      city: 'Karachi',
      notificationsEnabled: true,
    ),
    act: (b) => b.add(OnboardingSubmit()),
    verify: (b) {
      expect(b.state.status, OnboardingStatus.success);
      verify(() => settingsRepository.saveOnboardingSetup(any())).called(1);
      verify(() => settingsRepository.saveSettings(any())).called(1);
    },
  );

  blocTest<OnboardingBloc, OnboardingState>(
    'submit logs starting prayer when selected',
    build: () {
      stubCommonSubmitSuccess();
      when(
        () => prayerRepository.logPrayer(
          prayerName: PrayerName.maghrib,
          status: PrayerStatus.prayedOnTime,
          method: LogMethod.manual,
        ),
      ).thenAnswer(
        (_) async => Right(
          PrayerEntry(
            id: 1,
            prayerName: PrayerName.maghrib,
            date: 1,
            status: PrayerStatus.prayedOnTime,
            method: LogMethod.manual,
          ),
        ),
      );
      return bloc;
    },
    seed: () => const OnboardingState(
      city: 'Karachi',
      notificationsEnabled: false,
      startingPrayer: PrayerName.maghrib,
    ),
    act: (b) => b.add(OnboardingSubmit()),
    verify: (_) {
      verify(
        () => prayerRepository.logPrayer(
          prayerName: PrayerName.maghrib,
          status: PrayerStatus.prayedOnTime,
          method: LogMethod.manual,
        ),
      ).called(1);
    },
  );

  blocTest<OnboardingBloc, OnboardingState>(
    'submit ignores duplicate submissions while in progress',
    build: () {
      stubCommonSubmitSuccess();
      when(() => settingsRepository.saveOnboardingSetup(any())).thenAnswer(
        (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return const Right(null);
        },
      );
      return bloc;
    },
    seed: () => const OnboardingState(
      city: 'Karachi',
      notificationsEnabled: false,
    ),
    act: (b) async {
      b.add(OnboardingSubmit());
      b.add(OnboardingSubmit());
      await Future<void>.delayed(const Duration(milliseconds: 100));
    },
    verify: (_) {
      verify(() => settingsRepository.saveOnboardingSetup(any())).called(1);
      verify(() => settingsRepository.saveSettings(any())).called(1);
    },
  );
}

