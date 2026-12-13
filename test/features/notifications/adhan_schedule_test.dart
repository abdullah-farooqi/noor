import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/domain/services/adhan_reminder_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class _Notifications extends Mock implements NotificationRepository {}

class _Times extends Mock implements PrayerTimesRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(PrayerName.fajr);
  });

  test('a switched-off prayer keeps its reminder but never rings', () async {
    final repo = _Notifications();
    final times = _Times();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    DateTime at(int hour) =>
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day, hour);
    when(() => times.getPrayerTimesForDay(any())).thenAnswer(
      (_) async => Right(
        PrayerTimesEntity(
          date: localEpochDay(tomorrow),
          fajr: at(5),
          dhuhr: at(12),
          asr: at(16),
          maghrib: at(19),
          isha: at(21),
        ),
      ),
    );
    when(
      () => repo.cancelAllReminders(),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repo.schedulePrayerReminder(
        id: any(named: 'id'),
        prayerName: any(named: 'prayerName'),
        scheduledTime: any(named: 'scheduledTime'),
        body: any(named: 'body'),
        exact: any(named: 'exact'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repo.scheduleAdhan(
        id: any(named: 'id'),
        prayer: any(named: 'prayer'),
        scheduledTime: any(named: 'scheduledTime'),
        exact: any(named: 'exact'),
        sound: any(named: 'sound'),
      ),
    ).thenAnswer((_) async => const Right(null));

    await AdhanReminderScheduler(repo, times).schedulePrayerReminders(
      SettingsEntity.empty().withAdhan(PrayerName.fajr, false),
    );

    final rung = verify(
      () => repo.scheduleAdhan(
        id: any(named: 'id'),
        prayer: captureAny(named: 'prayer'),
        scheduledTime: any(named: 'scheduledTime'),
        exact: any(named: 'exact'),
        sound: any(named: 'sound'),
      ),
    ).captured.toSet();
    expect(rung, {...PrayerName.values}..remove(PrayerName.fajr));
    verify(
      () => repo.schedulePrayerReminder(
        id: any(named: 'id'),
        prayerName: 'Fajr',
        scheduledTime: any(named: 'scheduledTime'),
        body: any(named: 'body'),
        exact: any(named: 'exact'),
        payload: any(named: 'payload'),
      ),
    ).called(AdhanReminderScheduler.scheduleAheadDays);
  });
}
