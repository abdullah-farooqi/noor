import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/data/repositories/prayer_repository_impl.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/notifications/domain/services/check_in.dart';
import 'package:sqlite3/open.dart';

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

  tearDown(() => db.close());

  test('Yes logs the day it was asked about and clears the debt', () async {
    final yesterday = localEpochDay(DateTime.now()) - 1;
    await repository.ensureTodaysPrayersExist();
    await repository.logPrayer(
      prayerName: PrayerName.isha,
      status: PrayerStatus.missed,
      method: LogMethod.auto,
      forDay: dateFromEpochDay(yesterday),
    );

    await logFromCheckIn(
      checkInPayload(yesterday, PrayerName.isha),
      repository,
    );

    final prayed = (await db.select(db.prayers).get()).where(
      (p) => p.status == PrayerStatus.prayedOnTime.dbValue,
    );
    expect(prayed.single.date, yesterday);
    expect(await db.select(db.qazaQueue).get(), isEmpty);
  });

  test('a payload that cannot be read logs nothing', () async {
    await logFromCheckIn('{"route":"/dashboard"}', repository);
    await logFromCheckIn(null, repository);

    expect(await db.select(db.prayers).get(), isEmpty);
  });
}
