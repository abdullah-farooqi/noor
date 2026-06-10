import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:fpdart/fpdart.dart';
import 'package:noor/core/errors/failures.dart';

/// Repository interface for all Qaza recovery queue operations.
abstract class QazaRepository {
  /// Get the oldest N pending Qaza items (FIFO order — oldest missed first).
  Future<Either<Failure, List<QazaItem>>> getPendingQaza(int limit);

  /// Get Qaza items assigned to today's plan.
  Future<Either<Failure, List<QazaItem>>> getTodaysQaza();

  /// Get completed Qaza history (most recent first, limited).
  Future<Either<Failure, List<QazaItem>>> getQazaHistory(int limit);

  /// Mark a Qaza item as completed (prayed as make-up).
  Future<Either<Failure, void>> completeQazaItem(int qazaItemId);

  /// Add a new entry to the Qaza queue when a prayer is marked missed.
  Future<Either<Failure, void>> addQazaItem(
    PrayerName prayerName,
    int missedDate,
  );

  /// Reactive stream of today's assigned Qaza items.
  Stream<List<QazaItem>> watchTodaysQaza();
}
