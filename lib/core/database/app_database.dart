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
  BoolColumn get locationManualOverride =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastGraceModeResetDate => integer().nullable()();

  // --- New columns (additive) ---
  TextColumn get firebaseUid => text().nullable()();   // null = guest
  TextColumn get email => text().nullable()();
  TextColumn get displayName => text().nullable()();       // from Q1
  BoolColumn get isGuest => boolean().withDefault(const Constant(false))();
  BoolColumn get hasExistingQaza => boolean().withDefault(const Constant(false))();
  BoolColumn get enableAdhanAlerts => boolean().withDefault(const Constant(true))();
  BoolColumn get enableQazaReminders => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get graceModeEnabled => boolean().withDefault(const Constant(true))();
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

// adhan_preferences table
@DataClassName('AdhanPreferenceRow')
class AdhanPreferencesTable extends Table {
  TextColumn get prayerName => text()(); // Primary key: FAJR | DHUHR | ASR | MAGHRIB | ISHA
  BoolColumn get adhanEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get audioVariant => text().withDefault(const Constant('standard'))();
  RealColumn get volume => real().withDefault(const Constant(1.0))();
  IntColumn get snoozeDurationMinutes => integer().withDefault(const Constant(5))();
  IntColumn get maxSnoozeCount => integer().withDefault(const Constant(2))();
  IntColumn get preReminderMinutes => integer().withDefault(const Constant(10))();
  BoolColumn get vibrateEnabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {prayerName};
}

@lazySingleton
@DriftDatabase(tables: [
  Prayers,
  QazaQueue,
  Settings,
  PrayerTimes,
  AdhanPreferencesTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.executor(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA journal_mode = WAL');
    },
    onCreate: (m) async {
      await m.createAll();
      final prayersList = ['FAJR', 'DHUHR', 'ASR', 'MAGHRIB', 'ISHA'];
      for (final prayer in prayersList) {
        await into(adhanPreferencesTable).insert(
          AdhanPreferencesTableCompanion.insert(
            prayerName: prayer,
            audioVariant: Value(prayer == 'FAJR' ? 'fajr_standard' : 'standard'),
          ),
        );
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.alterTable(TableMigration(prayers));
      }
      if (from < 3) {
        await m.addColumn(settings, settings.lastGraceModeResetDate);
      }
      if (from < 4) {
        await m.createTable(adhanPreferencesTable);
        final prayersList = ['FAJR', 'DHUHR', 'ASR', 'MAGHRIB', 'ISHA'];
        for (final prayer in prayersList) {
          await into(adhanPreferencesTable).insert(
            AdhanPreferencesTableCompanion.insert(
              prayerName: prayer,
              audioVariant: Value(prayer == 'FAJR' ? 'fajr_standard' : 'standard'),
            ),
          );
        }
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
        await m.addColumn(settings, settings.enableAdhanAlerts);
        await m.addColumn(settings, settings.enableQazaReminders);
        await m.addColumn(settings, settings.createdAt);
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
