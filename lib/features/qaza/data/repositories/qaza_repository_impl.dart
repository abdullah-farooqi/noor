import 'package:noor/core/utils/epoch_day.dart';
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
      final today = localEpochDay(DateTime.now());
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
      final cutoff = localEpochDay(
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
      final today = localEpochDay(DateTime.now());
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
  Future<Either<Failure, void>> addManualQazaItem(PrayerName prayerName) async {
    try {
      await _db.transaction(() async {
        // Dated before the first logged day, one day further back per item, so
        // it never collides with a prayer the app tracks.
        final first =
            await (_db.select(_db.prayers)
                  ..orderBy([(p) => OrderingTerm.asc(p.date)])
                  ..limit(1))
                .getSingleOrNull();
        final taken =
            (await (_db.select(
                  _db.qazaQueue,
                )..where((q) => q.prayerName.equals(prayerName.dbValue))).get())
                .map((q) => q.missedDate)
                .toSet();
        var day = (first?.date ?? localEpochDay(DateTime.now())) - 1;
        while (taken.contains(day)) {
          day--;
        }
        await _db
            .into(_db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(prayerName.dbValue),
                missedDate: Value(day),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );
      });
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to add Qaza item: $e'));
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
          final existing =
              await (_db.select(_db.qazaQueue)..where(
                    (q) =>
                        q.prayerName.equals(item.prayerName.dbValue) &
                        q.missedDate.equals(item.missedDate),
                  ))
                  .getSingleOrNull();
          if (existing != null) continue;

          await _db
              .into(_db.qazaQueue)
              .insert(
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
    final today = localEpochDay(DateTime.now());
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
      final pendingCount = _db.qazaQueue.id.count(
        filter: _db.qazaQueue.status.equals(QazaStatus.pending.dbValue),
      );
      final assignedCount = _db.qazaQueue.id.count(
        filter: _db.qazaQueue.status.equals(QazaStatus.assignedToday.dbValue),
      );
      final completedCount = _db.qazaQueue.id.count(
        filter: _db.qazaQueue.status.equals(QazaStatus.completed.dbValue),
      );

      final query = _db.selectOnly(_db.qazaQueue)
        ..addColumns([
          _db.qazaQueue.missedDate,
          pendingCount,
          assignedCount,
          completedCount,
        ])
        ..where(
          _db.qazaQueue.missedDate.isBiggerOrEqualValue(startEpochDay) &
              _db.qazaQueue.missedDate.isSmallerOrEqualValue(endEpochDay),
        )
        ..groupBy([_db.qazaQueue.missedDate]);

      final rows = await query.get();

      final summaries = rows.map((row) {
        return QazaCalendarDaySummary(
          epochDay: row.read(_db.qazaQueue.missedDate)!,
          pendingCount: row.read(pendingCount) ?? 0,
          assignedCount: row.read(assignedCount) ?? 0,
          completedCount: row.read(completedCount) ?? 0,
        );
      }).toList();

      return Right(summaries);
    } catch (e) {
      return Left(CacheFailure('Failed to load Qaza calendar: $e'));
    }
  }

  @override
  Future<Either<Failure, List<QazaItem>>> getItemsForMissedDate(
    int missedDate,
  ) async {
    try {
      final rows = await (_db.select(
        _db.qazaQueue,
      )..where((q) => q.missedDate.equals(missedDate))).get();

      final domainItems = rows.map(_toDomainQaza).toList();

      // FIX Bug 5: Explicit priority ordering (pending → assigned → completed)
      domainItems.sort((a, b) {
        final priority = {
          QazaStatus.pending: 0,
          QazaStatus.assignedToday: 1,
          QazaStatus.completed: 2,
        };
        final valA = priority[a.status] ?? 3;
        final valB = priority[b.status] ?? 3;

        if (valA != valB) return valA.compareTo(valB);
        return a.prayerName.index.compareTo(b.prayerName.index);
      });

      return Right(domainItems);
    } catch (e) {
      return Left(CacheFailure('Failed to load Qaza items for date: $e'));
    }
  }
}
