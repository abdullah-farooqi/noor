import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// prayers table
class Prayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayerName => text()(); // FAJR, DHUHR, ASR, MAGHRIB, ISHA
  IntColumn get date => integer()(); // Epoch day (local timezone)
  TextColumn get status => text()(); // PRAYED_ON_TIME, QAZA, MISSED, NOT_LOGGED
  IntColumn get loggedAt => integer().nullable()(); // Epoch timestamp
  TextColumn get method =>
      text()(); // MANUAL, NOTIFICATION_TAP, AUTO, CORRECTION
  BoolColumn get isMutable => boolean().withDefault(const Constant(true))();
  IntColumn get correctionDeadline => integer().nullable()(); // Epoch timestamp

  @override
  List<Set<Column>> get uniqueKeys => [
    {date, prayerName},
  ];
}

// qaza_queue table
class QazaQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayerName => text()();
  IntColumn get missedDate => integer()(); // Epoch day when missed
  TextColumn get status => text()(); // PENDING, ASSIGNED_TODAY, COMPLETED
  IntColumn get assignedDate => integer().nullable()(); // Epoch day assigned
  IntColumn get completedDate => integer().nullable()(); // Epoch day completed
}

// settings table (single row)
class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get name => text().nullable()();
  TextColumn get city => text().withDefault(const Constant(''))();
  TextColumn get country => text().nullable()();
  IntColumn get calculationMethod => integer().withDefault(const Constant(1))();
  TextColumn get madhab => text().withDefault(const Constant('HANAFI'))();
  IntColumn get dailyQazaGoal => integer().withDefault(const Constant(1))();
  BoolColumn get streaksVisible =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get exactAlarmPermitted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get batteryWhitelistConfirmed =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingComplete =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastGraceModeResetDate => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// prayer_times table
class PrayerTimes extends Table {
  IntColumn get date => integer()(); // Epoch day
  IntColumn get fajr => integer()(); // Epoch timestamp
  IntColumn get dhuhr => integer()();
  IntColumn get asr => integer()();
  IntColumn get maghrib => integer()();
  IntColumn get isha => integer()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column> get primaryKey => {date};
}

@lazySingleton
@DriftDatabase(tables: [Prayers, QazaQueue, Settings, PrayerTimes])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.executor(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Prayers table unique index was added in schema v2
        // We recreate the prayers table or create the index if it didn't exist
        await m.alterTable(TableMigration(prayers));
      }
      if (from < 3) {
        await m.addColumn(settings, settings.lastGraceModeResetDate);
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'nur_database.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
