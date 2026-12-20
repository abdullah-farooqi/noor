import 'dart:ffi';
import 'package:sqlite3/open.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/data/repositories/prayer_repository_impl.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:drift/drift.dart';

void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0');
    });
  });

  late AppDatabase db;
  late PrayerRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.executor(NativeDatabase.memory());
    repository = PrayerRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('PrayerRepositoryImpl Tests', () {
    test('logPrayer correctly inserts or updates a prayer entry', () async {
      final logResult = await repository.logPrayer(
        prayerName: PrayerName.fajr,
        status: PrayerStatus.prayedOnTime,
        method: LogMethod.manual,
      );

      expect(logResult.isRight(), true);
      final entry = logResult.getOrElse((_) => throw Exception());
      expect(entry.prayerName, PrayerName.fajr);
      expect(entry.status, PrayerStatus.prayedOnTime);

      // Log again to verify upsert
      final updateResult = await repository.logPrayer(
        prayerName: PrayerName.fajr,
        status: PrayerStatus.qaza,
        method: LogMethod.correction,
      );

      expect(updateResult.isRight(), true);
      final updatedEntry = updateResult.getOrElse((_) => throw Exception());
      expect(updatedEntry.status, PrayerStatus.qaza);
      expect(updatedEntry.method, LogMethod.correction);
    });

    test(
      'autoMarkMissed marks missing and unlogged prayers without overwriting prayed entries',
      () async {
        final oldDate = DateTime.now().subtract(const Duration(days: 2));
        final oldEpochDay = localEpochDay(oldDate);

        await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                date: Value(oldEpochDay),
                status: Value(PrayerStatus.prayedOnTime.dbValue),
                method: Value(LogMethod.manual.dbValue),
              ),
            );
        await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.dhuhr.dbValue),
                date: Value(oldEpochDay),
                status: Value(PrayerStatus.notLogged.dbValue),
                method: Value(LogMethod.manual.dbValue),
              ),
            );

        final autoMarkResult = await repository.autoMarkMissed(oldDate);
        expect(autoMarkResult.isRight(), true);

        final prayers = await (db.select(
          db.prayers,
        )..where((p) => p.date.equals(oldEpochDay))).get();
        expect(prayers.length, 5);

        final fajr = prayers.singleWhere(
          (p) => p.prayerName == PrayerName.fajr.dbValue,
        );
        expect(fajr.status, PrayerStatus.prayedOnTime.dbValue);

        final missed = prayers.where(
          (p) => p.status == PrayerStatus.missed.dbValue,
        );
        expect(missed, hasLength(4));
        expect(missed.every((p) => p.isMutable), true);
        expect(missed.every((p) => p.correctionDeadline != null), true);

        final qazaQueueItems = await db.select(db.qazaQueue).get();
        expect(qazaQueueItems.length, 4);
        expect(
          qazaQueueItems.map((q) => q.prayerName),
          containsAll([
            PrayerName.dhuhr.dbValue,
            PrayerName.asr.dbValue,
            PrayerName.maghrib.dbValue,
            PrayerName.isha.dbValue,
          ]),
        );
        expect(qazaQueueItems.every((q) => q.missedDate == oldEpochDay), true);
      },
    );

    test(
      'autoMarkMissed does not create debt before app usage begins',
      () async {
        final oldDate = DateTime.now().subtract(const Duration(days: 2));

        final result = await repository.autoMarkMissed(oldDate);

        expect(result.isRight(), true);
        expect(await db.select(db.prayers).get(), isEmpty);
        expect(await db.select(db.qazaQueue).get(), isEmpty);
      },
    );

    test('autoMarkMissed fills a missing day after first usage', () async {
      final firstUsedDate = DateTime.now().subtract(const Duration(days: 4));
      final missingDate = DateTime.now().subtract(const Duration(days: 2));
      final firstUsedEpochDay = localEpochDay(firstUsedDate);
      final missingEpochDay = localEpochDay(missingDate);

      await db
          .into(db.prayers)
          .insert(
            PrayersCompanion(
              prayerName: Value(PrayerName.fajr.dbValue),
              date: Value(firstUsedEpochDay),
              status: Value(PrayerStatus.prayedOnTime.dbValue),
              method: Value(LogMethod.manual.dbValue),
            ),
          );

      final result = await repository.autoMarkMissed(missingDate);

      expect(result.isRight(), true);
      final prayers = await (db.select(
        db.prayers,
      )..where((p) => p.date.equals(missingEpochDay))).get();
      expect(prayers, hasLength(5));
      expect(
        prayers.every((p) => p.status == PrayerStatus.missed.dbValue),
        true,
      );

      final qazaQueueItems = await db.select(db.qazaQueue).get();
      expect(qazaQueueItems, hasLength(5));
      expect(
        qazaQueueItems.every((q) => q.missedDate == missingEpochDay),
        true,
      );
    });

    test(
      'correctPrayer permits corrections only if isMutable is true',
      () async {
        final todayEpochDay =
            DateTime.now().millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;

        final mutableId = await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                date: Value(todayEpochDay),
                status: Value(PrayerStatus.notLogged.dbValue),
                method: Value(LogMethod.manual.dbValue),
                isMutable: const Value(true),
              ),
            );

        final immutableId = await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.asr.dbValue),
                date: Value(todayEpochDay),
                status: Value(PrayerStatus.missed.dbValue),
                method: Value(LogMethod.manual.dbValue),
                isMutable: const Value(false),
              ),
            );

        // Correct mutable prayer
        final correctMutable = await repository.correctPrayer(
          mutableId,
          PrayerStatus.prayedOnTime,
        );
        expect(correctMutable.isRight(), true);

        // Attempt to correct immutable prayer
        final correctImmutable = await repository.correctPrayer(
          immutableId,
          PrayerStatus.prayedOnTime,
        );
        expect(correctImmutable.isLeft(), true);
      },
    );

    test(
      'correctPrayer rejects entries past the correction deadline',
      () async {
        final todayEpochDay =
            DateTime.now().millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
        final expiredDeadline = DateTime.now()
            .subtract(const Duration(minutes: 1))
            .millisecondsSinceEpoch;

        final prayerId = await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.isha.dbValue),
                date: Value(todayEpochDay),
                status: Value(PrayerStatus.missed.dbValue),
                method: Value(LogMethod.auto.dbValue),
                isMutable: const Value(true),
                correctionDeadline: Value(expiredDeadline),
              ),
            );

        final result = await repository.correctPrayer(
          prayerId,
          PrayerStatus.prayedOnTime,
        );

        expect(result.isLeft(), true);
        final prayer = await (db.select(
          db.prayers,
        )..where((p) => p.id.equals(prayerId))).getSingle();
        expect(prayer.status, PrayerStatus.missed.dbValue);
        expect(prayer.isMutable, false);
      },
    );

    test('assignQazaToToday returns early when daily goal is zero', () async {
      await db
          .into(db.qazaQueue)
          .insert(
            QazaQueueCompanion(
              prayerName: Value(PrayerName.fajr.dbValue),
              missedDate: const Value(19450),
              status: Value(QazaStatus.pending.dbValue),
            ),
          );

      final result = await repository.assignQazaToToday(0);
      expect(result.isRight(), true);

      final pending = await db.select(db.qazaQueue).get();
      expect(
        pending.every((q) => q.status == QazaStatus.pending.dbValue),
        true,
      );
    });

    test(
      'assignQazaToToday assigns the oldest pending items up to the daily goal',
      () async {
        final todayEpochDay =
            DateTime.now().millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;

        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.asr.dbValue),
                missedDate: const Value(19452),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                missedDate: const Value(19450),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.dhuhr.dbValue),
                missedDate: const Value(19451),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );

        final result = await repository.assignQazaToToday(2);
        expect(result.isRight(), true);

        final plan = (await repository.getDailyPlan(
          DateTime.now(),
        )).getOrElse((_) => throw Exception());
        expect(plan.qazaItems.length, 2);
        expect(plan.qazaItems[0].prayerName, PrayerName.fajr);
        expect(plan.qazaItems[1].prayerName, PrayerName.dhuhr);

        final assigned = await db.select(db.qazaQueue).get();
        expect(
          assigned.where(
            (q) =>
                q.status == QazaStatus.assignedToday.dbValue &&
                q.assignedDate == todayEpochDay,
          ),
          hasLength(2),
        );
      },
    );

    test(
      'completeAssignedQaza marks assigned qaza completed and daily plan counts it',
      () async {
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                missedDate: const Value(19450),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );

        await repository.assignQazaToToday(1);
        final beforePlan = (await repository.getDailyPlan(
          DateTime.now(),
        )).getOrElse((_) => throw Exception());
        final qazaId = beforePlan.qazaItems.first.id!;

        final result = await repository.completeAssignedQaza(qazaId);
        expect(result.isRight(), true);

        final afterPlan = (await repository.getDailyPlan(
          DateTime.now(),
        )).getOrElse((_) => throw Exception());
        expect(afterPlan.qazaItems.single.status, QazaStatus.completed);
        expect(afterPlan.completedItems, 1);
      },
    );

    test(
      'correctPrayer to prayed removes matching non-completed qaza debt',
      () async {
        final todayEpochDay =
            DateTime.now().millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
        final prayerId = await db
            .into(db.prayers)
            .insert(
              PrayersCompanion(
                prayerName: Value(PrayerName.maghrib.dbValue),
                date: Value(todayEpochDay),
                status: Value(PrayerStatus.missed.dbValue),
                method: Value(LogMethod.auto.dbValue),
                isMutable: const Value(true),
              ),
            );
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.maghrib.dbValue),
                missedDate: Value(todayEpochDay),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );

        final result = await repository.correctPrayer(
          prayerId,
          PrayerStatus.prayedOnTime,
        );
        expect(result.isRight(), true);

        expect(await db.select(db.qazaQueue).get(), isEmpty);
        final prayer = await (db.select(
          db.prayers,
        )..where((p) => p.id.equals(prayerId))).getSingle();
        expect(prayer.status, PrayerStatus.prayedOnTime.dbValue);
        expect(prayer.isMutable, false);
      },
    );

    test('a prayer cannot be logged before its time', () async {
      final now = DateTime.now();
      final today = localEpochDay(now);
      final past = now.subtract(const Duration(hours: 1));
      final later = now.add(const Duration(hours: 1));
      await db
          .into(db.prayerTimes)
          .insert(
            PrayerTimesCompanion(
              date: Value(today),
              fajr: Value(past.millisecondsSinceEpoch),
              dhuhr: Value(past.millisecondsSinceEpoch),
              asr: Value(past.millisecondsSinceEpoch),
              maghrib: Value(past.millisecondsSinceEpoch),
              isha: Value(later.millisecondsSinceEpoch),
              fetchedAt: Value(now.millisecondsSinceEpoch),
            ),
          );
      Future<bool> log(
        PrayerName prayer,
        PrayerStatus status, {
        DateTime? forDay,
      }) async => (await repository.logPrayer(
        prayerName: prayer,
        status: status,
        method: LogMethod.manual,
        forDay: forDay,
      )).isRight();

      expect(await log(PrayerName.isha, PrayerStatus.prayedOnTime), false);
      expect(await log(PrayerName.isha, PrayerStatus.missed), false);
      expect(await db.select(db.prayers).get(), isEmpty);
      expect(await db.select(db.qazaQueue).get(), isEmpty);
      expect(await log(PrayerName.fajr, PrayerStatus.prayedOnTime), true);
      // Undoing is always allowed.
      expect(await log(PrayerName.isha, PrayerStatus.notLogged), true);
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      expect(
        await log(PrayerName.fajr, PrayerStatus.prayedOnTime, forDay: tomorrow),
        false,
      );
    });

    test('one early log does not hide the other four prayers', () async {
      await repository.logPrayer(
        prayerName: PrayerName.fajr,
        status: PrayerStatus.prayedOnTime,
        method: LogMethod.manual,
      );
      await repository.ensureTodaysPrayersExist();

      final rows = await db.select(db.prayers).get();
      expect(rows.length, 5);
    });

    test('marking prayed after missed clears the debt', () async {
      for (final status in [PrayerStatus.missed, PrayerStatus.prayedOnTime]) {
        await repository.logPrayer(
          prayerName: PrayerName.asr,
          status: status,
          method: LogMethod.manual,
        );
      }

      expect(await db.select(db.qazaQueue).get(), isEmpty);
    });

    test('finishing the daily qaza goal does not assign another', () async {
      for (final day in [1, 2]) {
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                missedDate: Value(day),
                status: Value(QazaStatus.pending.dbValue),
              ),
            );
      }
      await repository.assignQazaToToday(1);
      final assigned = (await db.select(db.qazaQueue).get()).singleWhere(
        (q) => q.status == QazaStatus.assignedToday.dbValue,
      );
      await repository.completeAssignedQaza(assigned.id);
      await repository.assignQazaToToday(1);

      final rows = await db.select(db.qazaQueue).get();
      expect(
        rows.where((q) => q.status == QazaStatus.pending.dbValue).length,
        1,
      );
    });

    test('ticking a prayer keeps a debt added by hand today', () async {
      await db
          .into(db.qazaQueue)
          .insert(
            QazaQueueCompanion(
              prayerName: Value(PrayerName.fajr.dbValue),
              missedDate: Value(localEpochDay(DateTime.now())),
              status: Value(QazaStatus.pending.dbValue),
            ),
          );
      await repository.logPrayer(
        prayerName: PrayerName.fajr,
        status: PrayerStatus.prayedOnTime,
        method: LogMethod.manual,
      );

      expect(await db.select(db.qazaQueue).get(), hasLength(1));
    });
  });
}
