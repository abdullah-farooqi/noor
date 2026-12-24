import 'package:noor/core/utils/epoch_day.dart';
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart' show DateFormat;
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

  bool _correctionWindowExpired(Prayer prayer, DateTime now) {
    final deadline = prayer.correctionDeadline;
    if (deadline == null) return false;
    return DateTime.fromMillisecondsSinceEpoch(deadline).isBefore(now);
  }

  Future<void> _ensureQazaQueued({
    required String prayerName,
    required int missedDate,
  }) async {
    final existingQaza =
        await (_db.select(_db.qazaQueue)..where(
              (q) =>
                  q.prayerName.equals(prayerName) &
                  q.missedDate.equals(missedDate),
            ))
            .getSingleOrNull();

    if (existingQaza == null) {
      await _db
          .into(_db.qazaQueue)
          .insert(
            QazaQueueCompanion(
              prayerName: Value(prayerName),
              missedDate: Value(missedDate),
              status: Value(QazaStatus.pending.dbValue),
            ),
          );
    }
  }

  /// Why [prayer] of [day] cannot be logged yet, or null if it can. A day with
  /// no cached times cannot be judged and is let through.
  Future<String?> _notYetTime(PrayerName prayer, int day, DateTime now) async {
    if (day > localEpochDay(now)) return 'That day has not come yet.';
    final row = await (_db.select(
      _db.prayerTimes,
    )..where((t) => t.date.equals(day))).getSingleOrNull();
    if (row == null) return null;
    final start = DateTime.fromMillisecondsSinceEpoch(switch (prayer) {
      PrayerName.fajr => row.fajr,
      PrayerName.dhuhr => row.dhuhr,
      PrayerName.asr => row.asr,
      PrayerName.maghrib => row.maghrib,
      PrayerName.isha => row.isha,
    });
    if (!start.isAfter(now)) return null;
    final name = prayer.nameOn(start, attends: false);
    return '$name starts at ${DateFormat.jm().format(start)}.';
  }

  // ---------------------------------------------------------------------------
  // PrayerRepository implementation
  // ---------------------------------------------------------------------------

  @override
  Future<Either<Failure, PrayerEntry>> logPrayer({
    required PrayerName prayerName,
    required PrayerStatus status,
    required LogMethod method,
    DateTime? forDay,
  }) async {
    try {
      // FIX #10: Capture DateTime.now() once to avoid midnight-boundary split.
      final now = DateTime.now();
      final today = localEpochDay(forDay ?? now);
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

      if (status != PrayerStatus.notLogged) {
        final tooEarly = await _notYetTime(prayerName, today, now);
        if (tooEarly != null) return Left(ValidationFailure(tooEarly));
      }

      final previous =
          await (_db.select(_db.prayers)..where(
                (p) =>
                    p.date.equals(today) &
                    p.prayerName.equals(prayerName.dbValue),
              ))
              .getSingleOrNull();

      // FIX #2: Use DoUpdate with target to resolve conflicts on the composite unique key.
      await _db
          .into(_db.prayers)
          .insert(
            companion,
            onConflict: DoUpdate(
              (old) => companion,
              target: [_db.prayers.date, _db.prayers.prayerName],
            ),
          );

      // Query back by the composite key (date + prayerName) instead of by id,
      // because on conflict-update the returned id may not match the updated row.
      final row =
          await (_db.select(_db.prayers)..where(
                (p) =>
                    p.date.equals(today) &
                    p.prayerName.equals(prayerName.dbValue),
              ))
              .getSingle();

      // If a prayer is explicitly logged as missed (not confirmed as prayed),
      // immediately queue it in the Qaza ledger so it is never silently lost.
      if (status == PrayerStatus.missed) {
        await _ensureQazaQueued(
          prayerName: prayerName.dbValue,
          missedDate: today,
        );
      } else if (previous?.status == PrayerStatus.missed.dbValue) {
        // Only undo the debt an earlier "missed" queued. A debt added by hand
        // carries the same date and must survive.
        await (_db.delete(_db.qazaQueue)..where(
              (q) =>
                  q.prayerName.equals(prayerName.dbValue) &
                  q.missedDate.equals(today) &
                  q.status.equals(QazaStatus.completed.dbValue).not(),
            ))
            .go();
      }

      return Right(_toDomainPrayer(row));
    } catch (e) {
      return Left(CacheFailure('Failed to log prayer: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> ensureTodaysPrayersExist([
    DateTime? day,
  ]) async {
    try {
      final now = DateTime.now();
      final today = localEpochDay(day ?? now);
      final deadline = now.add(const Duration(days: 7));

      await _db.batch((batch) {
        for (final prayer in kDailyPrayers) {
          batch.insert(
            _db.prayers,
            PrayersCompanion(
              prayerName: Value(prayer.dbValue),
              date: Value(today),
              status: Value(PrayerStatus.notLogged.dbValue),
              loggedAt: Value(now.millisecondsSinceEpoch),
              method: Value(LogMethod.manual.dbValue),
              isMutable: const Value(true),
              correctionDeadline: Value(deadline.millisecondsSinceEpoch),
            ),
            // Ignore, not DoNothing(): the clash is on (date, prayerName), not id.
            mode: InsertMode.insertOrIgnore,
          );
        }
      });

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to ensure today\'s prayers: $e'));
    }
  }

  @override
  Future<Either<Failure, DailyPlan>> getDailyPlan(DateTime date) async {
    try {
      final epochDay = localEpochDay(date);
      final prayers = await (_db.select(
        _db.prayers,
      )..where((p) => p.date.equals(epochDay))).get();

      // FIX #6: Only count PRAYED_ON_TIME and QAZA as "completed".
      //         MISSED is NOT a completed prayer — it means the user didn't pray.
      final completed = prayers
          .where(
            (p) =>
                p.status == PrayerStatus.prayedOnTime.dbValue ||
                p.status == PrayerStatus.qaza.dbValue,
          )
          .length;

      // Fetch Qaza items assigned to this day, including items completed today.
      final qazaRows = await (_db.select(
        _db.qazaQueue,
      )..where((q) => q.assignedDate.equals(epochDay))).get();

      final qazaItems = qazaRows
          .map(
            (q) => QazaItem(
              id: q.id,
              prayerName: PrayerName.fromDb(q.prayerName),
              missedDate: q.missedDate,
              status: QazaStatus.fromDb(q.status),
              assignedDate: q.assignedDate,
              completedDate: q.completedDate,
            ),
          )
          .toList();

      return Right(
        DailyPlan(
          qazaItems: qazaItems,
          totalItems: 5 + qazaItems.length, // 5 daily + assigned Qaza
          completedItems:
              completed +
              qazaItems.where((q) => q.status == QazaStatus.completed).length,
        ),
      );
    } catch (e) {
      return Left(CacheFailure('Failed to get daily plan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> assignQazaToToday(int dailyGoal) async {
    try {
      if (dailyGoal <= 0) return const Right(null);

      final today = localEpochDay(DateTime.now());

      await _db.transaction(() async {
        // Return stale assignments from previous days to the pending queue.
        final assignedRows =
            await (_db.select(_db.qazaQueue)..where(
                  (q) => q.status.equals(QazaStatus.assignedToday.dbValue),
                ))
                .get();

        for (final row in assignedRows.where((q) => q.assignedDate != today)) {
          await (_db.update(
            _db.qazaQueue,
          )..where((q) => q.id.equals(row.id))).write(
            QazaQueueCompanion(
              status: Value(QazaStatus.pending.dbValue),
              assignedDate: const Value(null),
            ),
          );
        }

        // Completed items count too, or finishing one would pull in another.
        final existingToday = await (_db.select(
          _db.qazaQueue,
        )..where((q) => q.assignedDate.equals(today))).get();

        final remainingSlots = dailyGoal - existingToday.length;
        if (remainingSlots <= 0) return;

        final pendingRows =
            await (_db.select(_db.qazaQueue)
                  ..where((q) => q.status.equals(QazaStatus.pending.dbValue))
                  ..orderBy([
                    (q) => OrderingTerm.asc(q.missedDate),
                    (q) => OrderingTerm.asc(q.id),
                  ])
                  ..limit(remainingSlots))
                .get();

        for (final row in pendingRows) {
          await (_db.update(
            _db.qazaQueue,
          )..where((q) => q.id.equals(row.id))).write(
            QazaQueueCompanion(
              status: Value(QazaStatus.assignedToday.dbValue),
              assignedDate: Value(today),
            ),
          );
        }
      });

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to assign Qaza plan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> completeAssignedQaza(int qazaItemId) async {
    try {
      final today = localEpochDay(DateTime.now());
      final affectedRows =
          await (_db.update(_db.qazaQueue)..where(
                (q) =>
                    q.id.equals(qazaItemId) &
                    q.status.equals(QazaStatus.assignedToday.dbValue),
              ))
              .write(
                QazaQueueCompanion(
                  status: Value(QazaStatus.completed.dbValue),
                  completedDate: Value(today),
                ),
              );

      if (affectedRows == 0) {
        return const Left(CacheFailure('Qaza item is not assigned to today.'));
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to complete assigned Qaza: $e'));
    }
  }

  @override
  Future<Either<Failure, Set<int>>> getPrayedDays() async {
    try {
      final query = _db.selectOnly(_db.prayers, distinct: true)
        ..addColumns([_db.prayers.date])
        ..where(
          _db.prayers.status.isIn([
            PrayerStatus.prayedOnTime.dbValue,
            PrayerStatus.qaza.dbValue,
          ]),
        );
      final rows = await query.get();
      return Right({for (final r in rows) r.read(_db.prayers.date)!});
    } catch (e) {
      return Left(CacheFailure('Failed to read prayed days: $e'));
    }
  }

  @override
  Future<Either<Failure, List<PrayerEntry>>> getWeeklySummary() async {
    try {
      final today = localEpochDay(DateTime.now());
      final sevenDaysAgo = today - 7;

      final rows =
          await (_db.select(_db.prayers)
                ..where(
                  (p) =>
                      p.date.isBiggerOrEqualValue(sevenDaysAgo) &
                      p.date.isSmallerOrEqualValue(today),
                )
                ..orderBy([(p) => OrderingTerm.desc(p.date)]))
              .get();

      return Right(rows.map(_toDomainPrayer).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get weekly summary: $e'));
    }
  }

  @override
  Stream<List<PrayerEntry>> watchTodaysPrayers([DateTime? day]) {
    late final StreamController<List<PrayerEntry>> controller;
    StreamSubscription<List<PrayerEntry>>? dbSubscription;
    Timer? dayTimer;
    int? boundDay;

    Future<void> bindToCurrentDay() async {
      final currentDay = localEpochDay(day ?? DateTime.now());
      if (boundDay == currentDay) return;

      boundDay = currentDay;
      await dbSubscription?.cancel();
      dbSubscription =
          (_db.select(_db.prayers)
                ..where((p) => p.date.equals(currentDay))
                ..orderBy([(p) => OrderingTerm.asc(p.id)]))
              .watch()
              .map((rows) => rows.map(_toDomainPrayer).toList())
              .listen(controller.add, onError: controller.addError);
    }

    controller = StreamController<List<PrayerEntry>>(
      onListen: () {
        bindToCurrentDay();
        dayTimer = Timer.periodic(const Duration(minutes: 1), (_) {
          bindToCurrentDay();
        });
      },
      onCancel: () async {
        dayTimer?.cancel();
        await dbSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  void refresh() => _db.markTablesUpdated([_db.prayers, _db.qazaQueue]);

  @override
  Future<Either<Failure, void>> autoMarkMissed(
    DateTime date, {
    Iterable<PrayerName> prayers = kDailyPrayers,
  }) async {
    try {
      final epochDay = localEpochDay(date);
      final now = DateTime.now();
      final deadline = now.add(const Duration(days: 7));
      final firstPrayer =
          await (_db.select(_db.prayers)
                ..orderBy([(p) => OrderingTerm.asc(p.date)])
                ..limit(1))
              .getSingleOrNull();

      if (firstPrayer == null || epochDay < firstPrayer.date) {
        return const Right(null);
      }

      await _db.transaction(() async {
        for (final prayerName in prayers) {
          final existingPrayer =
              await (_db.select(_db.prayers)..where(
                    (p) =>
                        p.date.equals(epochDay) &
                        p.prayerName.equals(prayerName.dbValue),
                  ))
                  .getSingleOrNull();

          if (existingPrayer == null) {
            await _db
                .into(_db.prayers)
                .insert(
                  PrayersCompanion(
                    prayerName: Value(prayerName.dbValue),
                    date: Value(epochDay),
                    status: Value(PrayerStatus.missed.dbValue),
                    loggedAt: Value(now.millisecondsSinceEpoch),
                    method: Value(LogMethod.auto.dbValue),
                    isMutable: const Value(true),
                    correctionDeadline: Value(deadline.millisecondsSinceEpoch),
                  ),
                );
            await _ensureQazaQueued(
              prayerName: prayerName.dbValue,
              missedDate: epochDay,
            );
            continue;
          }

          final status = PrayerStatus.fromDb(existingPrayer.status);
          if (status == PrayerStatus.notLogged) {
            // Mark as MISSED but keep it mutable for the correction banner/window.
            await (_db.update(
              _db.prayers,
            )..where((p) => p.id.equals(existingPrayer.id))).write(
              PrayersCompanion(
                status: Value(PrayerStatus.missed.dbValue),
                loggedAt: Value(now.millisecondsSinceEpoch),
                method: Value(LogMethod.auto.dbValue),
                isMutable: const Value(true),
                correctionDeadline: Value(deadline.millisecondsSinceEpoch),
              ),
            );
            await _ensureQazaQueued(
              prayerName: existingPrayer.prayerName,
              missedDate: epochDay,
            );
          } else if (status == PrayerStatus.missed) {
            await _ensureQazaQueued(
              prayerName: existingPrayer.prayerName,
              missedDate: epochDay,
            );
          }
        }
      });
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to auto-mark missed prayers: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> correctPrayer(
    int prayerLogId,
    PrayerStatus newStatus,
  ) async {
    try {
      final prayer = await (_db.select(
        _db.prayers,
      )..where((p) => p.id.equals(prayerLogId))).getSingle();

      if (!prayer.isMutable) {
        return Left(
          const CacheFailure(
            'Prayer is no longer within the 7-day correction window.',
          ),
        );
      }

      final now = DateTime.now();

      if (_correctionWindowExpired(prayer, now)) {
        await (_db.update(_db.prayers)..where((p) => p.id.equals(prayerLogId)))
            .write(const PrayersCompanion(isMutable: Value(false)));
        return Left(
          const CacheFailure(
            'Prayer is no longer within the 7-day correction window.',
          ),
        );
      }

      await _db.transaction(() async {
        await (_db.update(
          _db.prayers,
        )..where((p) => p.id.equals(prayerLogId))).write(
          PrayersCompanion(
            status: Value(newStatus.dbValue),
            loggedAt: Value(now.millisecondsSinceEpoch),
            method: Value(LogMethod.correction.dbValue),
            isMutable: const Value(false),
          ),
        );

        if (newStatus == PrayerStatus.missed) {
          final existingQaza =
              await (_db.select(_db.qazaQueue)..where(
                    (q) =>
                        q.prayerName.equals(prayer.prayerName) &
                        q.missedDate.equals(prayer.date),
                  ))
                  .getSingleOrNull();

          if (existingQaza == null) {
            await _db
                .into(_db.qazaQueue)
                .insert(
                  QazaQueueCompanion(
                    prayerName: Value(prayer.prayerName),
                    missedDate: Value(prayer.date),
                    status: Value(QazaStatus.pending.dbValue),
                  ),
                );
          }
        } else {
          final qazaRows =
              await (_db.select(_db.qazaQueue)..where(
                    (q) =>
                        q.prayerName.equals(prayer.prayerName) &
                        q.missedDate.equals(prayer.date),
                  ))
                  .get();

          for (final qaza in qazaRows.where(
            (q) => q.status != QazaStatus.completed.dbValue,
          )) {
            await (_db.delete(
              _db.qazaQueue,
            )..where((q) => q.id.equals(qaza.id))).go();
          }
        }
      });

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to correct prayer: $e'));
    }
  }
}
