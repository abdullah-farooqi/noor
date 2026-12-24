import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'dart:ffi';
import 'package:sqlite3/open.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/features/qaza/data/repositories/qaza_repository_impl.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';

void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0');
    });
  });

  late AppDatabase db;
  late QazaRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.executor(NativeDatabase.memory());
    repository = QazaRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('QazaRepositoryImpl Tests', () {
    test('hand-added debts take days before the app, one each', () async {
      await db
          .into(db.prayers)
          .insert(
            PrayersCompanion(
              prayerName: Value(PrayerName.asr.dbValue),
              date: const Value(19450),
              status: Value(PrayerStatus.notLogged.dbValue),
              loggedAt: const Value(0),
              method: Value(LogMethod.manual.dbValue),
              isMutable: const Value(true),
              correctionDeadline: const Value(0),
            ),
          );

      await repository.addManualQazaItem(PrayerName.asr);
      await repository.addManualQazaItem(PrayerName.asr);

      final dates = (await db.select(db.qazaQueue).get()).map(
        (q) => q.missedDate,
      );
      expect(dates, [19449, 19448]);
    });

    test('addQazaItem inserts a new item as PENDING', () async {
      final result = await repository.addQazaItem(PrayerName.fajr, 19450);

      expect(result.isRight(), true);

      final pendingResult = await repository.getPendingQaza(10);
      expect(pendingResult.isRight(), true);

      final list = pendingResult.getOrElse((_) => []);
      expect(list.length, 1);
      expect(list.first.prayerName, PrayerName.fajr);
      expect(list.first.missedDate, 19450);
      expect(list.first.status, QazaStatus.pending);
    });

    test(
      'getPendingQaza returns items in FIFO order (oldest missed date first)',
      () async {
        // Add items in reverse chronological order
        await repository.addQazaItem(PrayerName.asr, 19452);
        await repository.addQazaItem(PrayerName.fajr, 19450);
        await repository.addQazaItem(PrayerName.dhuhr, 19451);

        final pendingResult = await repository.getPendingQaza(10);
        final list = pendingResult.getOrElse((_) => []);

        expect(list.length, 3);
        expect(list[0].prayerName, PrayerName.fajr); // 19450
        expect(list[1].prayerName, PrayerName.dhuhr); // 19451
        expect(list[2].prayerName, PrayerName.asr); // 19452
      },
    );

    test(
      'getRecentCompletedHistory returns only items within 7 days',
      () async {
        final today =
            DateTime.now().toLocal().millisecondsSinceEpoch ~/ 86400000;
        final oldDay = today - 10;

        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.fajr.dbValue),
                missedDate: Value(oldDay),
                status: Value(QazaStatus.completed.dbValue),
                completedDate: Value(oldDay),
              ),
            );
        await db
            .into(db.qazaQueue)
            .insert(
              QazaQueueCompanion(
                prayerName: Value(PrayerName.maghrib.dbValue),
                missedDate: Value(today - 1),
                status: Value(QazaStatus.completed.dbValue),
                completedDate: Value(today - 1),
              ),
            );

        final result = await repository.getRecentCompletedHistory(
          withinDays: 7,
        );
        expect(result.isRight(), true);
        final items = result.getOrElse((_) => throw Exception());
        expect(items, hasLength(1));
        expect(items.single.prayerName, PrayerName.maghrib);
      },
    );

    test(
      'completeQazaItem updates the item status to COMPLETED and sets date',
      () async {
        await repository.addQazaItem(PrayerName.fajr, 19450);

        final pendingResult = await repository.getPendingQaza(1);
        final item = pendingResult.getOrElse((_) => []).first;

        final completeResult = await repository.completeQazaItem(item.id!);
        expect(completeResult.isRight(), true);

        // Verify no longer pending
        final pendingAfter = await repository.getPendingQaza(1);
        expect(pendingAfter.getOrElse((_) => []).isEmpty, true);

        // Verify in history
        final historyResult = await repository.getQazaHistory(10);
        final history = historyResult.getOrElse((_) => []);
        expect(history.length, 1);
        expect(history.first.status, QazaStatus.completed);
        expect(history.first.completedDate, isA<int>());
      },
    );
  });
}
