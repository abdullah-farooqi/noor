import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/entities/daily_plan.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:fpdart/fpdart.dart';

/// Repository interface for all prayer logging and daily plan operations.
abstract class PrayerRepository {
  /// Log a single prayer with its status and how it was logged.
  Future<Either<Failure, PrayerEntry>> logPrayer({
    required PrayerName prayerName,
    required PrayerStatus status,
    required LogMethod method,
    DateTime? forDay,
  });

  /// Get the daily plan for a given date (today's current prayer + assigned Qaza).
  Future<Either<Failure, DailyPlan>> getDailyPlan(DateTime date);

  /// Assign the oldest pending Qaza items to today's recovery plan.
  Future<Either<Failure, void>> assignQazaToToday(int dailyGoal);

  /// Mark an assigned Qaza item as completed from today's plan.
  Future<Either<Failure, void>> completeAssignedQaza(int qazaItemId);

  /// Get prayer entries for the past 7 days for the weekly progress widget.
  Future<Either<Failure, List<PrayerEntry>>> getWeeklySummary();

  /// Every calendar day (epoch day) with at least one prayer offered.
  Future<Either<Failure, Set<int>>> getPrayedDays();

  /// Reactive stream of today's five prayer entries — rebuilt on any DB change.
  Stream<List<PrayerEntry>> watchTodaysPrayers([DateTime? day]);

  /// Inserts today's five NOT_LOGGED rows in one batch when missing.
  Future<Either<Failure, void>> ensureTodaysPrayersExist([DateTime? day]);

  /// Auto-mark unlogged prayers from a given date as MISSED (called by background worker).
  /// Re-runs live queries after another isolate wrote to the database.
  void refresh();

  Future<Either<Failure, void>> autoMarkMissed(
    DateTime date, {
    Iterable<PrayerName> prayers = kDailyPrayers,
  });

  /// Allow the user to correct an auto-marked entry within the 7-day mutable window.
  Future<Either<Failure, void>> correctPrayer(
    int prayerLogId,
    PrayerStatus newStatus,
  );
}
