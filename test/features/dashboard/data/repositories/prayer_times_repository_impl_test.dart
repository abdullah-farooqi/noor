import 'dart:ffi';
import 'package:sqlite3/open.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/data/datasources/aladhan_api_client.dart';
import 'package:noor/features/dashboard/data/repositories/prayer_times_repository_impl.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';

class MockAladhanApiClient extends Mock implements AladhanApiClient {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0');
    });
  });

  late AppDatabase db;
  late MockAladhanApiClient apiClient;
  late MockSettingsRepository settingsRepository;
  late PrayerTimesRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.executor(NativeDatabase.memory());
    apiClient = MockAladhanApiClient();
    settingsRepository = MockSettingsRepository();
    repository = PrayerTimesRepositoryImpl(db, apiClient, settingsRepository);
  });

  tearDown(() async {
    await db.close();
  });

  test('stores and reads prayer times using local epoch day', () async {
    const settings = SettingsEntity(
      city: 'Karachi',
      country: 'Pakistan',
      calculationMethod: 1,
      madhab: 'HANAFI',
      onboardingComplete: true,
    );

    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => right(settings));

    final today = DateTime(2024, 6, 14);
    final epochDay = localEpochDay(today);
    final base = DateTime(2024, 6, 14);

    when(
      () => apiClient.fetchMonthlyPrayerTimes(
        city: any(named: 'city'),
        country: any(named: 'country'),
        method: any(named: 'method'),
        madhab: any(named: 'madhab'),
        year: any(named: 'year'),
        month: any(named: 'month'),
      ),
    ).thenAnswer(
      (_) async => [
        PrayerTimesCompanion.insert(
          date: Value(epochDay),
          fajr: base.copyWith(hour: 4, minute: 30).millisecondsSinceEpoch,
          dhuhr: base.copyWith(hour: 13, minute: 0).millisecondsSinceEpoch,
          asr: base.copyWith(hour: 17, minute: 15).millisecondsSinceEpoch,
          maghrib: base.copyWith(hour: 19, minute: 20).millisecondsSinceEpoch,
          isha: base.copyWith(hour: 20, minute: 45).millisecondsSinceEpoch,
          fetchedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      ],
    );

    final result = await repository.getPrayerTimesForDay(today);

    result.fold((failure) => fail('expected success but got: $failure'), (
      times,
    ) {
      expect(times.date, epochDay);
      expect(times.fajr.hour, 4);
      expect(times.fajr.minute, 30);
    });

    verify(
      () => apiClient.fetchMonthlyPrayerTimes(
        city: 'Karachi',
        country: 'Pakistan',
        method: 1,
        madhab: 'HANAFI',
        year: 2024,
        month: 6,
      ),
    ).called(1);
  });

  test('invalidates cache when location signature changes', () async {
    final today = DateTime(2024, 6, 14);
    final epochDay = localEpochDay(today);
    final signature = prayerTimesCacheSignature(
      city: 'Karachi',
      country: 'Pakistan',
      method: 1,
      madhab: 'HANAFI',
    );

    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(
            city: const Value('Karachi'),
            country: const Value('Pakistan'),
            prayerTimesCacheSignature: Value(signature),
          ),
        );

    await db
        .into(db.prayerTimes)
        .insert(
          PrayerTimesCompanion.insert(
            date: Value(epochDay),
            fajr: today.millisecondsSinceEpoch,
            dhuhr: today.millisecondsSinceEpoch,
            asr: today.millisecondsSinceEpoch,
            maghrib: today.millisecondsSinceEpoch,
            isha: today.millisecondsSinceEpoch,
            fetchedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );

    when(() => settingsRepository.getSettings()).thenAnswer(
      (_) async => right(
        const SettingsEntity(
          city: 'Lahore',
          country: 'Pakistan',
          calculationMethod: 1,
          madhab: 'HANAFI',
          prayerTimesCacheSignature: 'old-signature',
        ),
      ),
    );

    when(
      () => apiClient.fetchMonthlyPrayerTimes(
        city: any(named: 'city'),
        country: any(named: 'country'),
        method: any(named: 'method'),
        madhab: any(named: 'madhab'),
        year: any(named: 'year'),
        month: any(named: 'month'),
      ),
    ).thenAnswer(
      (_) async => [
        PrayerTimesCompanion.insert(
          date: Value(epochDay),
          fajr: today.copyWith(hour: 4).millisecondsSinceEpoch,
          dhuhr: today.copyWith(hour: 13).millisecondsSinceEpoch,
          asr: today.copyWith(hour: 17).millisecondsSinceEpoch,
          maghrib: today.copyWith(hour: 19).millisecondsSinceEpoch,
          isha: today.copyWith(hour: 20).millisecondsSinceEpoch,
          fetchedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      ],
    );

    final result = await repository.getPrayerTimesForDay(today);

    expect(result.isRight(), isTrue);
    verify(
      () => apiClient.fetchMonthlyPrayerTimes(
        city: 'Lahore',
        country: 'Pakistan',
        method: 1,
        madhab: 'HANAFI',
        year: 2024,
        month: 6,
      ),
    ).called(1);
  });

  test(
    'computes times from the last position when the API is unreachable',
    () async {
      when(
        () => settingsRepository.getSettings(),
      ).thenAnswer((_) async => right(const SettingsEntity(city: 'Karachi')));
      when(
        () => apiClient.fetchMonthlyPrayerTimes(
          city: any(named: 'city'),
          country: any(named: 'country'),
          method: any(named: 'method'),
          madhab: any(named: 'madhab'),
          year: any(named: 'year'),
          month: any(named: 'month'),
        ),
      ).thenThrow(Exception('offline'));
      repository.locate = () async => (latitude: 24.86, longitude: 67.01);

      final result = await repository.getPrayerTimesForDay(
        DateTime(2026, 3, 21),
      );

      expect(result.isRight(), isTrue);
      // Not cached, so the API's times replace these once it is reachable.
      expect(await db.select(db.prayerTimes).get(), isEmpty);
    },
  );
}
