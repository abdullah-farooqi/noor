/// Canonical prayer name enum used across the entire app.
/// Prevents string typo bugs when referencing prayer names.
enum PrayerName {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha;

  /// Display name shown in the UI (e.g. on dashboard cards).
  String get displayName => switch (this) {
    PrayerName.fajr => 'Fajr',
    PrayerName.dhuhr => 'Dhuhr',
    PrayerName.asr => 'Asr',
    PrayerName.maghrib => 'Maghrib',
    PrayerName.isha => 'Isha',
  };

  /// Arabic name shown alongside the English label.
  String get arabicName => switch (this) {
    PrayerName.fajr => 'الفجر',
    PrayerName.dhuhr => 'الظهر',
    PrayerName.asr => 'العصر',
    PrayerName.maghrib => 'المغرب',
    PrayerName.isha => 'العشاء',
  };

  /// Friday's Dhuhr is Jumu'ah for someone who attends it.
  bool isJumuahOn(DateTime date, {required bool attends}) =>
      attends && this == PrayerName.dhuhr && date.weekday == DateTime.friday;

  String nameOn(DateTime date, {required bool attends}) =>
      isJumuahOn(date, attends: attends) ? "Jumu'ah" : displayName;

  String arabicNameOn(DateTime date, {required bool attends}) =>
      isJumuahOn(date, attends: attends) ? 'الجمعة' : arabicName;

  /// Serialised string stored in SQLite (stable across renames).
  String get dbValue => name.toUpperCase(); // FAJR, DHUHR, ASR, MAGHRIB, ISHA

  /// Deserialise from the DB string value.
  static PrayerName fromDb(String value) {
    return PrayerName.values.firstWhere(
      (e) => e.dbValue == value.toUpperCase(),
      orElse: () => throw ArgumentError('Unknown prayer name: $value'),
    );
  }

  /// Notification ID base offset so each prayer gets a unique ID per day.
  int get notificationIdOffset => switch (this) {
    PrayerName.fajr => 0,
    PrayerName.dhuhr => 1,
    PrayerName.asr => 2,
    PrayerName.maghrib => 3,
    PrayerName.isha => 4,
  };
}

/// All five daily prayers in chronological order.
const List<PrayerName> kDailyPrayers = [
  PrayerName.fajr,
  PrayerName.dhuhr,
  PrayerName.asr,
  PrayerName.maghrib,
  PrayerName.isha,
];

/// The madhab value for Shia (Ja'fari) timings.
const String kJafariMadhab = 'JAFARI';

/// Calculation methods offered for [madhab], by their AlAdhan number.
Map<int, String> calculationMethodsFor(String madhab) => madhab == kJafariMadhab
    ? const {
        0: 'Shia Ithna-Ashari, Leva Institute, Qum',
        7: 'Institute of Geophysics, University of Tehran',
      }
    : const {
        1: 'University of Islamic Sciences, Karachi',
        2: 'Islamic Society of North America (ISNA)',
        3: 'Muslim World League (MWL)',
        4: 'Umm Al-Qura University, Makkah',
        5: 'Egyptian General Authority of Survey',
      };

/// [method] if [madhab] offers it, otherwise the first one it does.
int calculationMethodFor(String madhab, int method) {
  final methods = calculationMethodsFor(madhab);
  return methods.containsKey(method) ? method : methods.keys.first;
}
