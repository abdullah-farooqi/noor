import 'package:noor/core/constants/prayer_constants.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';

abstract class NotificationRepository {
  /// Snoozed adhans use ids from here up and survive rescheduling.
  static const int snoozeIdBase = 2000000;

  /// An adhan stops ringing on its own after this long.
  static const Duration adhanTimeout = Duration(minutes: 3);

  /// "Did you pray?" with a button that logs the prayer.
  Future<Either<Failure, void>> scheduleCheckIn({
    required int id,
    required String title,
    required DateTime scheduledTime,
    required String payload,
    bool exact = true,
  });

  Future<Either<Failure, void>> cancel(int id);

  Future<Either<Failure, bool>> checkPermission();

  Future<Either<Failure, bool>> requestPermission();

  Future<Either<Failure, bool>> canScheduleExactAlarms();

  Future<Either<Failure, bool>> requestExactAlarmPermission();

  /// Alarm-volume notification that loops until the user stops it.
  Future<Either<Failure, void>> scheduleAdhan({
    required int id,
    required PrayerName prayer,
    required DateTime scheduledTime,
    bool exact = true,
    String sound = '',
    bool jumuah = false,
  });

  /// Stops a ringing adhan.
  Future<Either<Failure, void>> stopAdhan(int id);

  Future<Either<Failure, void>> schedulePrayerReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  });

  /// Friday and Islamic event notices.
  Future<Either<Failure, void>> scheduleCalendarNotice({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    bool exact = true,
    String? payload,
  });

  Future<Either<Failure, void>> scheduleQazaReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  });

  Future<Either<Failure, void>> scheduleEveningSummary({
    required int id,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  });

  Future<Either<Failure, void>> scheduleWeeklyReset({
    required int id,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
    String? payload,
  });

  Future<Either<Failure, void>> cancelAllReminders({bool keepSnoozes = false});

  Future<Either<Failure, void>> showPrayerGateStickyReminder({
    required String prayerName,
    required String prayerDbValue,
  });

  /// Schedules a sticky notification at [windowStart] using zonedSchedule so
  /// it is delivered by the OS even when the Flutter engine is not running.
  Future<Either<Failure, void>> schedulePrayerGateWindowNotification({
    required String prayerName,
    required String prayerDbValue,
    required DateTime windowStart,
    required DateTime windowEnd,
  });

  Future<Either<Failure, void>> cancelPrayerGateStickyReminder();
}
