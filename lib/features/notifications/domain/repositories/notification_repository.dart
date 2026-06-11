import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';

abstract class NotificationRepository {
  Future<Either<Failure, bool>> checkPermission();

  Future<Either<Failure, bool>> requestPermission();

  Future<Either<Failure, bool>> canScheduleExactAlarms();

  Future<Either<Failure, bool>> requestExactAlarmPermission();

  Future<Either<Failure, void>> schedulePrayerReminder({
    required int id,
    required String prayerName,
    required DateTime scheduledTime,
    required String body,
    bool exact = true,
  });

  Future<Either<Failure, void>> cancelAllReminders();
}
