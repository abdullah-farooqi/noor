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
        jumuah: any(named: 'jumuah'),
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
        jumuah: any(named: 'jumuah'),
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

  test(
    'Friday rings as Jumuah at Dhuhr and warns before the mosque time',
    () async {
      final repo = _Notifications();
      final times = _Times();
      // The Friday after this week's, so every time is still ahead.
      final now = DateTime.now();
      final friday = DateTime(
        now.year,
        now.month,
        now.day + (DateTime.friday - now.weekday) % 7,
      );
      final ahead = friday.difference(now).inDays >= 1
          ? friday
          : DateTime(friday.year, friday.month, friday.day + 7);
      DateTime at(int hour) =>
          DateTime(ahead.year, ahead.month, ahead.day, hour);
      when(() => times.getPrayerTimesForDay(any())).thenAnswer(
        (_) async => Right(
          PrayerTimesEntity(
            date: localEpochDay(ahead),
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
          jumuah: any(named: 'jumuah'),
        ),
      ).thenAnswer((_) async => const Right(null));
      when(
        () => repo.scheduleCalendarNotice(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledTime: any(named: 'scheduledTime'),
          exact: any(named: 'exact'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => const Right(null));

      final result = await AdhanReminderScheduler(repo, times)
          .schedulePrayerReminders(
            SettingsEntity.empty().copyWith(
              jumuahTime: '13:15',
              kahfReminder: true,
            ),
          );

      expect(result.isRight(), isTrue);
      final jumuahAt = DateTime(ahead.year, ahead.month, ahead.day, 13, 15);
      verify(
        () => repo.scheduleAdhan(
          id: any(named: 'id'),
          prayer: PrayerName.dhuhr,
          // Dhuhr, not the mosque time: no ringing during the khutbah.
          scheduledTime: at(12),
          exact: any(named: 'exact'),
          sound: any(named: 'sound'),
          jumuah: true,
        ),
      ).called(greaterThan(0));
      verify(
        () => repo.scheduleCalendarNotice(
          id: any(named: 'id'),
          title: any(named: 'title', that: startsWith("Jumu'ah at 1:15")),
          scheduledTime: jumuahAt.subtract(const Duration(hours: 1)),
          body: any(named: 'body'),
          exact: any(named: 'exact'),
          payload: any(named: 'payload'),
        ),
      ).called(greaterThan(0));
      // One per Friday inside the scheduling window.
      final kahf = DateTime(friday.year, friday.month, friday.day, 9);
      if (kahf.isAfter(now)) {
        verify(
          () => repo.scheduleCalendarNotice(
            id: any(named: 'id'),
            title: 'Surah al-Kahf',
            body: any(named: 'body'),
            scheduledTime: kahf,
            exact: any(named: 'exact'),
            payload: any(named: 'payload'),
          ),
        ).called(1);
      }
    },
  );
}
