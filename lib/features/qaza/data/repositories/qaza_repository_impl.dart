import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/qaza/domain/entities/qaza_calendar_day.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';
import 'package:fpdart/fpdart.dart';

@LazySingleton(as: QazaRepository)
class QazaRepositoryImpl implements QazaRepository {
  final AppDatabase _db;

  QazaRepositoryImpl(this._db);

  int _epochDay(DateTime date) =>
      date.toLocal().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  QazaItem _toDomainQaza(QazaQueueData row) {
    return QazaItem(
      id: row.id,
      prayerName: PrayerName.fromDb(row.prayerName),
      missedDate: row.missedDate,
      status: QazaStatus.fromDb(row.status),
      assignedDate: row.assignedDate,
      completedDate: row.completedDate,
    );
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getPendingQaza(int limit) async {
    try {
      final rows =
          await (_db.select(_db.qazaQueue)
                ..where((q) => q.status.equals(QazaStatus.pending.dbValue))
                ..orderBy([
                  (q) => OrderingTerm.asc(q.missedDate),
                  (q) => OrderingTerm.asc(q.id),
                ])
                ..limit(limit))
              .get();
      return Right(rows.map(_toDomainQaza).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get pending Qaza items: $e'));
    }
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getTodaysQaza() async {
    try {
      final today = _epochDay(DateTime.now());
      final rows =
          await (_db.select(_db.qazaQueue)..where(
                (q) =>
                    q.status.equals(QazaStatus.assignedToday.dbValue) &
                    q.assignedDate.equals(today),
              ))
              .get();
      return Right(rows.map(_toDomainQaza).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get today\'s Qaza items: $e'));
    }
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getRecentCompletedHistory({
    int withinDays = 7,
  }) async {
    try {
      final cutoff = _epochDay(
        DateTime.now().subtract(Duration(days: withinDays)),
      );
      final rows =
          await (_db.select(_db.qazaQueue)
                ..where(
                  (q) =>
                      q.status.equals(QazaStatus.completed.dbValue) &
                      q.completedDate.isBiggerOrEqualValue(cutoff),
                )
                ..orderBy([
                  (q) => OrderingTerm.desc(q.completedDate),
                  (q) => OrderingTerm.desc(q.id),
                ]))
              .get();
      return Right(rows.map(_toDomainQaza).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get recent Qaza history: $e'));
    }
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getQazaHistory(int limit) async {
    try {
      final rows =
          await (_db.select(_db.qazaQueue)
                ..where((q) => q.status.equals(QazaStatus.completed.dbValue))
                ..orderBy([
                  (q) => OrderingTerm.desc(q.completedDate),
                  (q) => OrderingTerm.desc(q.id),
                ])
                ..limit(limit))
              .get();
      return Right(rows.map(_toDomainQaza).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get Qaza history: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> completeQazaItem(int qazaItemId) async {
    try {
      final today = _epochDay(DateTime.now());
      await (_db.update(
        _db.qazaQueue,
      )..where((q) => q.id.equals(qazaItemId))).write(
        QazaQueueCompanion(
          status: Value(QazaStatus.completed.dbValue),
          completedDate: Value(today),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to complete Qaza item: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addQazaItem(
    PrayerName prayerName,
    int missedDate,
  ) async {
    return addQazaItemsBatch([
      (prayerName: prayerName, missedDate: missedDate),
    ]);
  }

  @override
  Future<Either<Failure, void>> addQazaItemsBatch(
    List<({PrayerName prayerName, int missedDate})> items,
  ) async {
    if (items.isEmpty) return const Right(null);

    try {
      await _db.transaction(() async {
        for (final item in items) {
          final existing = await (_db.select(_db.qazaQueue)..where(
                (q) =>
                    q.prayerName.equals(item.prayerName.dbValue) &
                    q.missedDate.equals(item.missedDate),
              ))
              .getSingleOrNull();
          if (existing != null) continue;

          await _db.into(_db.qazaQueue).insert(
                QazaQueueCompanion(
                  prayerName: Value(item.prayerName.dbValue),
                  missedDate: Value(item.missedDate),
                  status: Value(QazaStatus.pending.dbValue),
                ),
              );
        }
      });
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to add Qaza items: $e'));
    }
  }

  @override
  Stream<List<QazaItem>> watchTodaysQaza() {
    final today = _epochDay(DateTime.now());
    return (_db.select(_db.qazaQueue)..where(
          (q) =>
              q.status.equals(QazaStatus.assignedToday.dbValue) &
              q.assignedDate.equals(today),
        ))
        .watch()
        .map((rows) => rows.map(_toDomainQaza).toList());
  }

  @override
  Future<Either<Failure, List<QazaCalendarDaySummary>>> getCalendarSummaries({
    required int startEpochDay,
    required int endEpochDay,
  }) async {
    try {
      final rows = await (_db.select(_db.qazaQueue)..where(
            (q) =>
                q.missedDate.isBiggerOrEqualValue(startEpochDay) &
                q.missedDate.isSmallerOrEqualValue(endEpochDay),
          ))
          .get();

      final summaries = <int, QazaCalendarDaySummary>{};
      for (final row in rows) {
        final existing = summaries[row.missedDate];
        final status = QazaStatus.fromDb(row.status);
        summaries[row.missedDate] = QazaCalendarDaySummary(
          epochDay: row.missedDate,
          pendingCount:
              (existing?.pendingCount ?? 0) +
              (status == QazaStatus.pending ? 1 : 0),
          assignedCount:
              (existing?.assignedCount ?? 0) +
              (status == QazaStatus.assignedToday ? 1 : 0),
          completedCount:
              (existing?.completedCount ?? 0) +
              (status == QazaStatus.completed ? 1 : 0),
        );
      }

      return Right(summaries.values.toList());
    } catch (e) {
      return Left(CacheFailure('Failed to load Qaza calendar: $e'));
    }
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getItemsForMissedDate(
    int missedDate,
  ) async {
    try {
      final rows = await (_db.select(_db.qazaQueue)
            ..where((q) => q.missedDate.equals(missedDate))
            ..orderBy([
              (q) => OrderingTerm.asc(q.status),
              (q) => OrderingTerm.asc(q.prayerName),
            ]))
          .get();
      return Right(rows.map(_toDomainQaza).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to load Qaza items for date: $e'));
    }
  }
}
