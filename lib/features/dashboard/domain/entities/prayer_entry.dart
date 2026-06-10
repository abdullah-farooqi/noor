import 'package:noor/core/constants/prayer_constants.dart';

enum PrayerStatus {
  notLogged,
  prayedOnTime,
  qaza,
  missed;

  String get displayName => switch (this) {
        PrayerStatus.notLogged => 'Not Logged',
        PrayerStatus.prayedOnTime => 'Prayed',
        PrayerStatus.qaza => 'Qaza',
        PrayerStatus.missed => 'Missed',
      };

  /// Serialised string for SQLite storage.
  String get dbValue => switch (this) {
        PrayerStatus.notLogged => 'NOT_LOGGED',
        PrayerStatus.prayedOnTime => 'PRAYED_ON_TIME',
        PrayerStatus.qaza => 'QAZA',
        PrayerStatus.missed => 'MISSED',
      };

  static PrayerStatus fromDb(String value) {
    return PrayerStatus.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => PrayerStatus.notLogged,
    );
  }
}

enum LogMethod {
  manual,
  notificationTap,
  auto,
  correction;

  String get dbValue => switch (this) {
        LogMethod.manual => 'MANUAL',
        LogMethod.notificationTap => 'NOTIFICATION_TAP',
        LogMethod.auto => 'AUTO',
        LogMethod.correction => 'CORRECTION',
      };

  static LogMethod fromDb(String value) {
    return LogMethod.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => LogMethod.manual,
    );
  }
}

/// Domain entity representing one logged prayer entry in the database.
class PrayerEntry {
  final int? id;
  final PrayerName prayerName;
  final int date; // Epoch day (local timezone)
  final PrayerStatus status;
  final DateTime? loggedAt;
  final LogMethod method;
  final bool isMutable;
  final DateTime? correctionDeadline; // 7-day window

  const PrayerEntry({
    this.id,
    required this.prayerName,
    required this.date,
    required this.status,
    this.loggedAt,
    this.method = LogMethod.manual,
    this.isMutable = true,
    this.correctionDeadline,
  });

  PrayerEntry copyWith({
    int? id,
    PrayerName? prayerName,
    int? date,
    PrayerStatus? status,
    DateTime? loggedAt,
    LogMethod? method,
    bool? isMutable,
    DateTime? correctionDeadline,
  }) {
    return PrayerEntry(
      id: id ?? this.id,
      prayerName: prayerName ?? this.prayerName,
      date: date ?? this.date,
      status: status ?? this.status,
      loggedAt: loggedAt ?? this.loggedAt,
      method: method ?? this.method,
      isMutable: isMutable ?? this.isMutable,
      correctionDeadline: correctionDeadline ?? this.correctionDeadline,
    );
  }

  @override
  String toString() =>
      'PrayerEntry(id: $id, prayer: ${prayerName.displayName}, date: $date, status: ${status.displayName})';
}
