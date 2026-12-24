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

// Top-level indices for Prayers
Index get idxPrayersDate => Index(
  'idx_prayers_date',
  'CREATE INDEX IF NOT EXISTS idx_prayers_date ON prayers (date);',
);
Index get idxPrayersStatus => Index(
  'idx_prayers_status',
  'CREATE INDEX IF NOT EXISTS idx_prayers_status ON prayers (status);',
);

// qaza_queue table
class QazaQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayerName => text()();
  IntColumn get missedDate => integer()(); // Epoch day when missed
  TextColumn get status => text()(); // PENDING, ASSIGNED_TODAY, COMPLETED
  IntColumn get assignedDate => integer().nullable()(); // Epoch day assigned
  IntColumn get completedDate => integer().nullable()(); // Epoch day completed
}

// Top-level indices for QazaQueue
Index get idxQazaMissedDate => Index(
  'idx_qaza_missed_date',
  'CREATE INDEX IF NOT EXISTS idx_qaza_missed_date ON qaza_queue (missed_date);',
);
Index get idxQazaStatus => Index(
  'idx_qaza_status',
  'CREATE INDEX IF NOT EXISTS idx_qaza_status ON qaza_queue (status);',
);
Index get idxQazaAssignedDate => Index(
  'idx_qaza_assigned_date',
  'CREATE INDEX IF NOT EXISTS idx_qaza_assigned_date ON qaza_queue (assigned_date);',
);
Index get idxQazaCompletedDate => Index(
  'idx_qaza_completed_date',
  'CREATE INDEX IF NOT EXISTS idx_qaza_completed_date ON qaza_queue (completed_date);',
);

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
  BoolColumn get locationManualOverride =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastGraceModeResetDate => integer().nullable()();

  // --- New columns (additive) ---
  TextColumn get firebaseUid => text().nullable()(); // null = guest
  TextColumn get email => text().nullable()();
  TextColumn get displayName => text().nullable()(); // from Q1
  BoolColumn get isGuest => boolean().withDefault(const Constant(false))();
  BoolColumn get hasExistingQaza =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get enableQazaReminders =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get graceModeEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get scheduledAlarmsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get prayerTimesCacheSignature => text().nullable()();

  // --- Prayer Gate ---
  BoolColumn get prayerGateEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get systemOverlayEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get systemOverlayPermissionGranted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get lastGraceBypassed => text().nullable()();
  TextColumn get blockedAppPackages =>
      text().withDefault(const Constant('[]'))();

  // --- Adhan ---
  TextColumn get adhanPrayers =>
      text().withDefault(const Constant('FAJR,DHUHR,ASR,MAGHRIB,ISHA'))();

  /// content:// URI picked by the user; null means the phone's alarm sound.
  TextColumn get adhanSound => text().nullable()();

  // --- Calendar and Jumu'ah ---
  IntColumn get hijriAdjustment => integer().withDefault(const Constant(0))();
  BoolColumn get jumuahEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get jumuahTime => text().nullable()(); // HH:mm, mosque time
  BoolColumn get jumuahReminder =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get kahfReminder => boolean().withDefault(const Constant(false))();
  BoolColumn get eventReminders =>
      boolean().withDefault(const Constant(false))();
  TextColumn get jumuahDone =>
      text().withDefault(const Constant(''))(); // epochDay:0,2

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
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA journal_mode = WAL');
    },
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.alterTable(TableMigration(prayers));
      }
      if (from < 3) {
        await m.addColumn(settings, settings.lastGraceModeResetDate);
      }
      if (from < 5) {
        await m.addColumn(settings, settings.locationManualOverride);
      }
      if (from < 6) {
        await m.addColumn(settings, settings.firebaseUid);
        await m.addColumn(settings, settings.email);
        await m.addColumn(settings, settings.displayName);
        await m.addColumn(settings, settings.isGuest);
        await m.addColumn(settings, settings.hasExistingQaza);
        await m.addColumn(settings, settings.enableQazaReminders);
        // SQLite cannot add a column whose default is an expression. The
        // rebuild at the end of this upgrade restores the real default.
        await customStatement(
          'ALTER TABLE settings ADD COLUMN created_at INTEGER NOT NULL '
          'DEFAULT 0',
        );
        await customStatement(
          "UPDATE settings SET created_at = CAST(strftime('%s', 'now') "
          'AS INTEGER)',
        );
        await m.addColumn(settings, settings.graceModeEnabled);
      }
      if (from < 7) {
        await m.addColumn(settings, settings.prayerTimesCacheSignature);
        // Prior cache rows used UTC epoch days and omitted madhab — force refetch.
        await delete(prayerTimes).go();
      }
      if (from < 8) {
        await m.addColumn(settings, settings.prayerGateEnabled);
        await m.addColumn(settings, settings.systemOverlayEnabled);
        await m.addColumn(settings, settings.systemOverlayPermissionGranted);
        await m.addColumn(settings, settings.lastGraceBypassed);
        await m.addColumn(settings, settings.blockedAppPackages);
      }
      if (from < 9) {
        await m.createIndex(idxPrayersDate);
        await m.createIndex(idxPrayersStatus);
        await m.createIndex(idxQazaMissedDate);
        await m.createIndex(idxQazaStatus);
        await m.createIndex(idxQazaAssignedDate);
        await m.createIndex(idxQazaCompletedDate);
      }
      if (from < 10) {
        // Persistent alarm index — survives process restarts (Bug 1.2).
        await m.addColumn(settings, settings.scheduledAlarmsJson);
      }
      if (from < 11) {
        await m.addColumn(settings, settings.adhanPrayers);
        await m.addColumn(settings, settings.adhanSound);
      }
      if (from < 12) {
        await m.addColumn(settings, settings.hijriAdjustment);
        await m.addColumn(settings, settings.jumuahEnabled);
        await m.addColumn(settings, settings.jumuahTime);
        await m.addColumn(settings, settings.jumuahReminder);
        await m.addColumn(settings, settings.kahfReminder);
        await m.addColumn(settings, settings.eventReminders);
        await m.addColumn(settings, settings.jumuahDone);
      }
      // Last: this rebuild needs every current column to exist.
      if (from < 6) {
        await m.alterTable(TableMigration(settings));
      }
    },
  );
}

/// The notification's "Yes" writes from a second connection; wait, not fail.
void _waitForLock(dynamic database) =>
    database.execute('PRAGMA busy_timeout = 5000;');

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'nur_database.sqlite'));
    return NativeDatabase.createInBackground(file, setup: _waitForLock);
  });
}
