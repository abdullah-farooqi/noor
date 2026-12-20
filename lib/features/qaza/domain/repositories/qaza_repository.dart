import 'package:fpdart/fpdart.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/qaza/domain/entities/qaza_calendar_day.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/core/errors/failures.dart';

/// Repository interface for all Qaza recovery queue operations.
abstract class QazaRepository {
  /// Get the oldest N pending Qaza items (FIFO order — oldest missed first).
  Future<Either<Failure, List<QazaItem>>> getPendingQaza(int limit);

  /// Get Qaza items assigned to today's plan.
  Future<Either<Failure, List<QazaItem>>> getTodaysQaza();

  /// Get completed Qaza history (most recent first, limited).
  Future<Either<Failure, List<QazaItem>>> getQazaHistory(int limit);

  /// Completed Qaza within the last [withinDays] days (default 7).
  Future<Either<Failure, List<QazaItem>>> getRecentCompletedHistory({
    int withinDays = 7,
  });

  /// Mark a Qaza item as completed (prayed as make-up).
  Future<Either<Failure, void>> completeQazaItem(int qazaItemId);

  /// Add a new entry to the Qaza queue when a prayer is marked missed.
  /// A debt from before the app, typed in by hand.
  Future<Either<Failure, void>> addManualQazaItem(PrayerName prayerName);

  Future<Either<Failure, void>> addQazaItem(
    PrayerName prayerName,
    int missedDate,
  );

  /// Batch-insert pending Qaza rows (onboarding history seeding).
  Future<Either<Failure, void>> addQazaItemsBatch(
    List<({PrayerName prayerName, int missedDate})> items,
  );

  /// Reactive stream of today's assigned Qaza items.
  Stream<List<QazaItem>> watchTodaysQaza();

  /// Calendar summaries grouped by missed date for a visible month window.
  Future<Either<Failure, List<QazaCalendarDaySummary>>> getCalendarSummaries({
    required int startEpochDay,
    required int endEpochDay,
  });

  /// All qaza rows whose missed date falls on [missedDate].
  Future<Either<Failure, List<QazaItem>>> getItemsForMissedDate(int missedDate);
}
