import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/dashboard/domain/entities/daily_plan.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:fpdart/fpdart.dart';

/// Concrete implementation of [PrayerRepository] using the local Drift SQLite database.
@LazySingleton(as: PrayerRepository)
class PrayerRepositoryImpl implements PrayerRepository {
  final AppDatabase _db;

  PrayerRepositoryImpl(this._db);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Convert an epoch day (integer) + [PrayerName] to a Drift query filter value.
  int _epochDay(DateTime date) =>
      date.toLocal().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  PrayerEntry _toDomainPrayer(Prayer row) {
    return PrayerEntry(
      id: row.id,
      prayerName: PrayerName.fromDb(row.prayerName),
      date: row.date,
      status: PrayerStatus.fromDb(row.status),
      loggedAt: row.loggedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.loggedAt!)
          : null,
      method: LogMethod.fromDb(row.method),
      isMutable: row.isMutable,
      correctionDeadline: row.correctionDeadline != null
          ? DateTime.fromMillisecondsSinceEpoch(row.correctionDeadline!)
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // PrayerRepository implementation
  // ---------------------------------------------------------------------------

  @override
  Future<Either<Failure, PrayerEntry>> logPrayer({
    required PrayerName prayerName,
    required PrayerStatus status,
    required LogMethod method,
  }) async {
    try {
      final today = _epochDay(DateTime.now());
      final now = DateTime.now();
      // 7-day correction deadline from the time of logging
      final deadline = now.add(const Duration(days: 7));

      final companion = PrayersCompanion(
        prayerName: Value(prayerName.dbValue),
        date: Value(today),
        status: Value(status.dbValue),
        loggedAt: Value(now.millisecondsSinceEpoch),
        method: Value(method.dbValue),
        isMutable: const Value(true),
        correctionDeadline: Value(deadline.millisecondsSinceEpoch),
      );

      // Upsert: if an entry for this prayer & date already exists, update it.
      final id = await _db.into(_db.prayers).insertOnConflictUpdate(companion);
      final row = await (_db.select(_db.prayers)
            ..where((p) => p.id.equals(id)))
          .getSingle();

      return Right(_toDomainPrayer(row));
    } catch (e) {
      return Left(CacheFailure('Failed to log prayer: $e'));
    }
  }

  @override
  Future<Either<Failure, DailyPlan>> getDailyPlan(DateTime date) async {
    try {
      final epochDay = _epochDay(date);
      final prayers = await (_db.select(_db.prayers)
            ..where((p) => p.date.equals(epochDay)))
          .get();

      final completed =
          prayers.where((p) => p.status != PrayerStatus.notLogged.dbValue).length;

      // Fetch today's assigned Qaza items
      final qazaRows = await (_db.select(_db.qazaQueue)
            ..where((q) =>
                q.status.equals(QazaStatus.assignedToday.dbValue) &
                q.assignedDate.equals(epochDay)))
          .get();

      final qazaItems = qazaRows
          .map((q) => QazaItem(
                id: q.id,
                prayerName: PrayerName.fromDb(q.prayerName),
                missedDate: q.missedDate,
                status: QazaStatus.fromDb(q.status),
                assignedDate: q.assignedDate,
                completedDate: q.completedDate,
              ))
          .toList();

      return Right(DailyPlan(
        qazaItems: qazaItems,
        totalItems: 5 + qazaItems.length, // 5 daily + assigned Qaza
        completedItems: completed + qazaItems.where((q) => q.status == QazaStatus.completed).length,
      ));
    } catch (e) {
      return Left(CacheFailure('Failed to get daily plan: $e'));
    }
  }

  @override
  Future<Either<Failure, List<PrayerEntry>>> getWeeklySummary() async {
    try {
      final today = _epochDay(DateTime.now());
      final sevenDaysAgo = today - 7;

      final rows = await (_db.select(_db.prayers)
            ..where((p) => p.date.isBiggerOrEqualValue(sevenDaysAgo) &
                p.date.isSmallerOrEqualValue(today))
            ..orderBy([(p) => OrderingTerm.desc(p.date)]))
          .get();

      return Right(rows.map(_toDomainPrayer).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get weekly summary: $e'));
    }
  }

  @override
  Stream<List<PrayerEntry>> watchTodaysPrayers() {
    final today = _epochDay(DateTime.now());
    return (_db.select(_db.prayers)
          ..where((p) => p.date.equals(today))
          ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .watch()
        .map((rows) => rows.map(_toDomainPrayer).toList());
  }

  @override
  Future<Either<Failure, void>> autoMarkMissed(DateTime date) async {
    try {
      final epochDay = _epochDay(date);
      // Find all prayers that are NOT_LOGGED for the given date
      final unlogged = await (_db.select(_db.prayers)
            ..where((p) =>
                p.date.equals(epochDay) &
                p.status.equals(PrayerStatus.notLogged.dbValue)))
          .get();

      for (final prayer in unlogged) {
        // Mark as MISSED and lock as immutable after 7-day window
        await (_db.update(_db.prayers)..where((p) => p.id.equals(prayer.id)))
            .write(PrayersCompanion(
          status: Value(PrayerStatus.missed.dbValue),
          isMutable: const Value(false),
        ));

        // Add to Qaza queue
        await _db.into(_db.qazaQueue).insert(QazaQueueCompanion(
              prayerName: Value(prayer.prayerName),
              missedDate: Value(epochDay),
              status: Value(QazaStatus.pending.dbValue),
            ));
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to auto-mark missed prayers: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> correctPrayer(
      int prayerLogId, PrayerStatus newStatus) async {
    try {
      final prayer = await (_db.select(_db.prayers)
            ..where((p) => p.id.equals(prayerLogId)))
          .getSingle();

      if (!prayer.isMutable) {
        return Left(const CacheFailure('Prayer is no longer within the 7-day correction window.'));
      }

      await (_db.update(_db.prayers)
            ..where((p) => p.id.equals(prayerLogId)))
          .write(PrayersCompanion(status: Value(newStatus.dbValue)));

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to correct prayer: $e'));
    }
  }
}
