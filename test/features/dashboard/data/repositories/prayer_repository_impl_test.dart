import 'dart:ffi';
import 'package:sqlite3/open.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/features/dashboard/data/repositories/prayer_repository_impl.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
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

    test('autoMarkMissed moves unlogged prayers to MISSED status and queues them in QazaQueue', () async {
      final today = DateTime.now();
      final todayEpochDay = today.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

      // Seed an unlogged prayer
      await db.into(db.prayers).insert(PrayersCompanion(
            prayerName: Value(PrayerName.dhuhr.dbValue),
            date: Value(todayEpochDay),
            status: Value(PrayerStatus.notLogged.dbValue),
            method: Value(LogMethod.manual.dbValue),
          ));

      final autoMarkResult = await repository.autoMarkMissed(today);
      expect(autoMarkResult.isRight(), true);

      // Verify prayer status is now MISSED
      final prayers = await db.select(db.prayers).get();
      expect(prayers.first.status, PrayerStatus.missed.dbValue);
      expect(prayers.first.isMutable, false);

      // Verify it was queued in QazaQueue
      final qazaQueueItems = await db.select(db.qazaQueue).get();
      expect(qazaQueueItems.length, 1);
      expect(qazaQueueItems.first.prayerName, PrayerName.dhuhr.dbValue);
      expect(qazaQueueItems.first.missedDate, todayEpochDay);
    });

    test('correctPrayer permits corrections only if isMutable is true', () async {
      final todayEpochDay = DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

      final mutableId = await db.into(db.prayers).insert(PrayersCompanion(
            prayerName: Value(PrayerName.fajr.dbValue),
            date: Value(todayEpochDay),
            status: Value(PrayerStatus.notLogged.dbValue),
            method: Value(LogMethod.manual.dbValue),
            isMutable: const Value(true),
          ));

      final immutableId = await db.into(db.prayers).insert(PrayersCompanion(
            prayerName: Value(PrayerName.asr.dbValue),
            date: Value(todayEpochDay),
            status: Value(PrayerStatus.missed.dbValue),
            method: Value(LogMethod.manual.dbValue),
            isMutable: const Value(false),
          ));

      // Correct mutable prayer
      final correctMutable = await repository.correctPrayer(mutableId, PrayerStatus.prayedOnTime);
      expect(correctMutable.isRight(), true);

      // Attempt to correct immutable prayer
      final correctImmutable = await repository.correctPrayer(immutableId, PrayerStatus.prayedOnTime);
      expect(correctImmutable.isLeft(), true);
    });
  });
}
