import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:sqlite3/open.dart';

/// Schemas dumped from the database code at each committed version.
const _schemas = <int, List<String>>{
  1: [
    "CREATE TABLE \"prayers\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"logged_at\" INTEGER NULL, \"method\" TEXT NOT NULL, \"is_mutable\" INTEGER NOT NULL DEFAULT 1 CHECK (\"is_mutable\" IN (0, 1)), \"correction_deadline\" INTEGER NULL)",
    "CREATE TABLE \"qaza_queue\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"missed_date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"assigned_date\" INTEGER NULL, \"completed_date\" INTEGER NULL)",
    "CREATE TABLE \"settings\" (\"id\" INTEGER NOT NULL DEFAULT 1, \"name\" TEXT NULL, \"city\" TEXT NOT NULL DEFAULT '', \"country\" TEXT NULL, \"calculation_method\" INTEGER NOT NULL DEFAULT 1, \"madhab\" TEXT NOT NULL DEFAULT 'HANAFI', \"daily_qaza_goal\" INTEGER NOT NULL DEFAULT 1, \"streaks_visible\" INTEGER NOT NULL DEFAULT 0 CHECK (\"streaks_visible\" IN (0, 1)), \"notifications_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"notifications_enabled\" IN (0, 1)), \"exact_alarm_permitted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"exact_alarm_permitted\" IN (0, 1)), \"battery_whitelist_confirmed\" INTEGER NOT NULL DEFAULT 0 CHECK (\"battery_whitelist_confirmed\" IN (0, 1)), \"onboarding_complete\" INTEGER NOT NULL DEFAULT 0 CHECK (\"onboarding_complete\" IN (0, 1)), PRIMARY KEY (\"id\"))",
    "CREATE TABLE \"prayer_times\" (\"date\" INTEGER NOT NULL, \"fajr\" INTEGER NOT NULL, \"dhuhr\" INTEGER NOT NULL, \"asr\" INTEGER NOT NULL, \"maghrib\" INTEGER NOT NULL, \"isha\" INTEGER NOT NULL, \"fetched_at\" INTEGER NOT NULL, PRIMARY KEY (\"date\"))",
  ],
  2: [
    "CREATE TABLE \"prayers\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"logged_at\" INTEGER NULL, \"method\" TEXT NOT NULL, \"is_mutable\" INTEGER NOT NULL DEFAULT 1 CHECK (\"is_mutable\" IN (0, 1)), \"correction_deadline\" INTEGER NULL, UNIQUE (\"date\", \"prayer_name\"))",
    "CREATE TABLE \"qaza_queue\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"missed_date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"assigned_date\" INTEGER NULL, \"completed_date\" INTEGER NULL)",
    "CREATE TABLE \"settings\" (\"id\" INTEGER NOT NULL DEFAULT 1, \"name\" TEXT NULL, \"city\" TEXT NOT NULL DEFAULT '', \"country\" TEXT NULL, \"calculation_method\" INTEGER NOT NULL DEFAULT 1, \"madhab\" TEXT NOT NULL DEFAULT 'HANAFI', \"daily_qaza_goal\" INTEGER NOT NULL DEFAULT 1, \"streaks_visible\" INTEGER NOT NULL DEFAULT 0 CHECK (\"streaks_visible\" IN (0, 1)), \"notifications_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"notifications_enabled\" IN (0, 1)), \"exact_alarm_permitted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"exact_alarm_permitted\" IN (0, 1)), \"battery_whitelist_confirmed\" INTEGER NOT NULL DEFAULT 0 CHECK (\"battery_whitelist_confirmed\" IN (0, 1)), \"onboarding_complete\" INTEGER NOT NULL DEFAULT 0 CHECK (\"onboarding_complete\" IN (0, 1)), PRIMARY KEY (\"id\"))",
    "CREATE TABLE \"prayer_times\" (\"date\" INTEGER NOT NULL, \"fajr\" INTEGER NOT NULL, \"dhuhr\" INTEGER NOT NULL, \"asr\" INTEGER NOT NULL, \"maghrib\" INTEGER NOT NULL, \"isha\" INTEGER NOT NULL, \"fetched_at\" INTEGER NOT NULL, PRIMARY KEY (\"date\"))",
  ],
  3: [
    "CREATE TABLE \"prayers\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"logged_at\" INTEGER NULL, \"method\" TEXT NOT NULL, \"is_mutable\" INTEGER NOT NULL DEFAULT 1 CHECK (\"is_mutable\" IN (0, 1)), \"correction_deadline\" INTEGER NULL, UNIQUE (\"date\", \"prayer_name\"))",
    "CREATE TABLE \"qaza_queue\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"missed_date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"assigned_date\" INTEGER NULL, \"completed_date\" INTEGER NULL)",
    "CREATE TABLE \"settings\" (\"id\" INTEGER NOT NULL DEFAULT 1, \"name\" TEXT NULL, \"city\" TEXT NOT NULL DEFAULT '', \"country\" TEXT NULL, \"calculation_method\" INTEGER NOT NULL DEFAULT 1, \"madhab\" TEXT NOT NULL DEFAULT 'HANAFI', \"daily_qaza_goal\" INTEGER NOT NULL DEFAULT 1, \"streaks_visible\" INTEGER NOT NULL DEFAULT 0 CHECK (\"streaks_visible\" IN (0, 1)), \"notifications_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"notifications_enabled\" IN (0, 1)), \"exact_alarm_permitted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"exact_alarm_permitted\" IN (0, 1)), \"battery_whitelist_confirmed\" INTEGER NOT NULL DEFAULT 0 CHECK (\"battery_whitelist_confirmed\" IN (0, 1)), \"onboarding_complete\" INTEGER NOT NULL DEFAULT 0 CHECK (\"onboarding_complete\" IN (0, 1)), \"last_grace_mode_reset_date\" INTEGER NULL, PRIMARY KEY (\"id\"))",
    "CREATE TABLE \"prayer_times\" (\"date\" INTEGER NOT NULL, \"fajr\" INTEGER NOT NULL, \"dhuhr\" INTEGER NOT NULL, \"asr\" INTEGER NOT NULL, \"maghrib\" INTEGER NOT NULL, \"isha\" INTEGER NOT NULL, \"fetched_at\" INTEGER NOT NULL, PRIMARY KEY (\"date\"))",
  ],
  8: [
    "CREATE TABLE \"prayers\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"logged_at\" INTEGER NULL, \"method\" TEXT NOT NULL, \"is_mutable\" INTEGER NOT NULL DEFAULT 1 CHECK (\"is_mutable\" IN (0, 1)), \"correction_deadline\" INTEGER NULL, UNIQUE (\"date\", \"prayer_name\"))",
    "CREATE TABLE \"qaza_queue\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"missed_date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"assigned_date\" INTEGER NULL, \"completed_date\" INTEGER NULL)",
    "CREATE TABLE \"settings\" (\"id\" INTEGER NOT NULL DEFAULT 1, \"name\" TEXT NULL, \"city\" TEXT NOT NULL DEFAULT '', \"country\" TEXT NULL, \"calculation_method\" INTEGER NOT NULL DEFAULT 1, \"madhab\" TEXT NOT NULL DEFAULT 'HANAFI', \"daily_qaza_goal\" INTEGER NOT NULL DEFAULT 1, \"streaks_visible\" INTEGER NOT NULL DEFAULT 0 CHECK (\"streaks_visible\" IN (0, 1)), \"notifications_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"notifications_enabled\" IN (0, 1)), \"exact_alarm_permitted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"exact_alarm_permitted\" IN (0, 1)), \"battery_whitelist_confirmed\" INTEGER NOT NULL DEFAULT 0 CHECK (\"battery_whitelist_confirmed\" IN (0, 1)), \"onboarding_complete\" INTEGER NOT NULL DEFAULT 0 CHECK (\"onboarding_complete\" IN (0, 1)), \"location_manual_override\" INTEGER NOT NULL DEFAULT 0 CHECK (\"location_manual_override\" IN (0, 1)), \"last_grace_mode_reset_date\" INTEGER NULL, \"firebase_uid\" TEXT NULL, \"email\" TEXT NULL, \"display_name\" TEXT NULL, \"is_guest\" INTEGER NOT NULL DEFAULT 0 CHECK (\"is_guest\" IN (0, 1)), \"has_existing_qaza\" INTEGER NOT NULL DEFAULT 0 CHECK (\"has_existing_qaza\" IN (0, 1)), \"enable_adhan_alerts\" INTEGER NOT NULL DEFAULT 1 CHECK (\"enable_adhan_alerts\" IN (0, 1)), \"enable_qaza_reminders\" INTEGER NOT NULL DEFAULT 1 CHECK (\"enable_qaza_reminders\" IN (0, 1)), \"created_at\" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), \"grace_mode_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"grace_mode_enabled\" IN (0, 1)), \"prayer_times_cache_signature\" TEXT NULL, \"prayer_gate_enabled\" INTEGER NOT NULL DEFAULT 0 CHECK (\"prayer_gate_enabled\" IN (0, 1)), \"system_overlay_enabled\" INTEGER NOT NULL DEFAULT 0 CHECK (\"system_overlay_enabled\" IN (0, 1)), \"system_overlay_permission_granted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"system_overlay_permission_granted\" IN (0, 1)), \"last_grace_bypassed\" TEXT NULL, \"blocked_app_packages\" TEXT NOT NULL DEFAULT '[]', PRIMARY KEY (\"id\"))",
    "CREATE TABLE \"prayer_times\" (\"date\" INTEGER NOT NULL, \"fajr\" INTEGER NOT NULL, \"dhuhr\" INTEGER NOT NULL, \"asr\" INTEGER NOT NULL, \"maghrib\" INTEGER NOT NULL, \"isha\" INTEGER NOT NULL, \"fetched_at\" INTEGER NOT NULL, PRIMARY KEY (\"date\"))",
    "CREATE TABLE \"adhan_preferences_table\" (\"prayer_name\" TEXT NOT NULL, \"adhan_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"adhan_enabled\" IN (0, 1)), \"audio_variant\" TEXT NOT NULL DEFAULT 'standard', \"volume\" REAL NOT NULL DEFAULT 1.0, \"snooze_duration_minutes\" INTEGER NOT NULL DEFAULT 5, \"max_snooze_count\" INTEGER NOT NULL DEFAULT 2, \"pre_reminder_minutes\" INTEGER NOT NULL DEFAULT 10, \"vibrate_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"vibrate_enabled\" IN (0, 1)), PRIMARY KEY (\"prayer_name\"))",
  ],
  11: [
    "CREATE TABLE \"prayers\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"logged_at\" INTEGER NULL, \"method\" TEXT NOT NULL, \"is_mutable\" INTEGER NOT NULL DEFAULT 1 CHECK (\"is_mutable\" IN (0, 1)), \"correction_deadline\" INTEGER NULL, UNIQUE (\"date\", \"prayer_name\"))",
    "CREATE TABLE \"qaza_queue\" (\"id\" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \"prayer_name\" TEXT NOT NULL, \"missed_date\" INTEGER NOT NULL, \"status\" TEXT NOT NULL, \"assigned_date\" INTEGER NULL, \"completed_date\" INTEGER NULL)",
    "CREATE TABLE \"settings\" (\"id\" INTEGER NOT NULL DEFAULT 1, \"name\" TEXT NULL, \"city\" TEXT NOT NULL DEFAULT '', \"country\" TEXT NULL, \"calculation_method\" INTEGER NOT NULL DEFAULT 1, \"madhab\" TEXT NOT NULL DEFAULT 'HANAFI', \"daily_qaza_goal\" INTEGER NOT NULL DEFAULT 1, \"streaks_visible\" INTEGER NOT NULL DEFAULT 0 CHECK (\"streaks_visible\" IN (0, 1)), \"notifications_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"notifications_enabled\" IN (0, 1)), \"exact_alarm_permitted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"exact_alarm_permitted\" IN (0, 1)), \"battery_whitelist_confirmed\" INTEGER NOT NULL DEFAULT 0 CHECK (\"battery_whitelist_confirmed\" IN (0, 1)), \"onboarding_complete\" INTEGER NOT NULL DEFAULT 0 CHECK (\"onboarding_complete\" IN (0, 1)), \"location_manual_override\" INTEGER NOT NULL DEFAULT 0 CHECK (\"location_manual_override\" IN (0, 1)), \"last_grace_mode_reset_date\" INTEGER NULL, \"firebase_uid\" TEXT NULL, \"email\" TEXT NULL, \"display_name\" TEXT NULL, \"is_guest\" INTEGER NOT NULL DEFAULT 0 CHECK (\"is_guest\" IN (0, 1)), \"has_existing_qaza\" INTEGER NOT NULL DEFAULT 0 CHECK (\"has_existing_qaza\" IN (0, 1)), \"enable_adhan_alerts\" INTEGER NOT NULL DEFAULT 1 CHECK (\"enable_adhan_alerts\" IN (0, 1)), \"enable_qaza_reminders\" INTEGER NOT NULL DEFAULT 1 CHECK (\"enable_qaza_reminders\" IN (0, 1)), \"created_at\" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), \"grace_mode_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"grace_mode_enabled\" IN (0, 1)), \"prayer_times_cache_signature\" TEXT NULL, \"prayer_gate_enabled\" INTEGER NOT NULL DEFAULT 0 CHECK (\"prayer_gate_enabled\" IN (0, 1)), \"system_overlay_enabled\" INTEGER NOT NULL DEFAULT 0 CHECK (\"system_overlay_enabled\" IN (0, 1)), \"system_overlay_permission_granted\" INTEGER NOT NULL DEFAULT 0 CHECK (\"system_overlay_permission_granted\" IN (0, 1)), \"last_grace_bypassed\" TEXT NULL, \"blocked_app_packages\" TEXT NOT NULL DEFAULT '[]', \"scheduled_alarms_json\" TEXT NOT NULL DEFAULT '{}', \"adhan_prayers\" TEXT NOT NULL DEFAULT 'FAJR,DHUHR,ASR,MAGHRIB,ISHA', \"adhan_sound\" TEXT NULL, PRIMARY KEY (\"id\"))",
    "CREATE TABLE \"prayer_times\" (\"date\" INTEGER NOT NULL, \"fajr\" INTEGER NOT NULL, \"dhuhr\" INTEGER NOT NULL, \"asr\" INTEGER NOT NULL, \"maghrib\" INTEGER NOT NULL, \"isha\" INTEGER NOT NULL, \"fetched_at\" INTEGER NOT NULL, PRIMARY KEY (\"date\"))",
    "CREATE TABLE \"adhan_preferences_table\" (\"prayer_name\" TEXT NOT NULL, \"adhan_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"adhan_enabled\" IN (0, 1)), \"audio_variant\" TEXT NOT NULL DEFAULT 'standard', \"volume\" REAL NOT NULL DEFAULT 1.0, \"snooze_duration_minutes\" INTEGER NOT NULL DEFAULT 5, \"max_snooze_count\" INTEGER NOT NULL DEFAULT 2, \"pre_reminder_minutes\" INTEGER NOT NULL DEFAULT 10, \"vibrate_enabled\" INTEGER NOT NULL DEFAULT 1 CHECK (\"vibrate_enabled\" IN (0, 1)), PRIMARY KEY (\"prayer_name\"))",
  ],
};

void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0');
    });
  });

  for (final MapEntry(key: version, value: schema) in _schemas.entries) {
    test('upgrading from version $version keeps the history', () async {
      final db = AppDatabase.executor(
        NativeDatabase.memory(
          setup: (raw) {
            schema.forEach(raw.execute);
            raw
              ..execute(
                "INSERT INTO prayers (prayer_name, date, status, "
                "method) VALUES ('FAJR', 1, 'PRAYED_ON_TIME', 'MANUAL')",
              )
              ..execute(
                "INSERT INTO qaza_queue (prayer_name, missed_date, "
                "status) VALUES ('ISHA', 1, 'PENDING')",
              )
              ..execute("INSERT INTO settings (id, city) VALUES (1, 'Karachi')")
              ..execute('PRAGMA user_version = $version');
          },
        ),
      );
      addTearDown(db.close);

      final settings = await db.select(db.settings).getSingle();
      expect(settings.city, 'Karachi');
      expect(settings.adhanSound, isNull);
      expect(settings.hijriAdjustment, 0);
      expect(settings.jumuahEnabled, isTrue);
      expect(settings.createdAt.year, greaterThan(2000));
      // A row written after the upgrade gets a real creation date too.
      await db.delete(db.settings).go();
      await db.into(db.settings).insert(const SettingsCompanion());
      final fresh = await db.select(db.settings).getSingle();
      expect(fresh.createdAt.year, greaterThan(2000));
      expect(await db.select(db.prayers).get(), hasLength(1));
      expect(await db.select(db.qazaQueue).get(), hasLength(1));
    });
  }
}
