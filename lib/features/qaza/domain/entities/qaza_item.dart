import 'package:noor/core/constants/prayer_constants.dart';

enum QazaStatus {
  pending,
  assignedToday,
  completed;

  String get dbValue => switch (this) {
        QazaStatus.pending => 'PENDING',
        QazaStatus.assignedToday => 'ASSIGNED_TODAY',
        QazaStatus.completed => 'COMPLETED',
      };

  static QazaStatus fromDb(String value) {
    return QazaStatus.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => QazaStatus.pending,
    );
  }
}

/// Domain entity representing one missed prayer in the FIFO Qaza recovery queue.
class QazaItem {
  final int? id;
  final PrayerName prayerName;
  final int missedDate; // Epoch day when missed
  final QazaStatus status;
  final int? assignedDate; // Epoch day it was assigned to today's plan
  final int? completedDate; // Epoch day it was made up

  const QazaItem({
    this.id,
    required this.prayerName,
    required this.missedDate,
    required this.status,
    this.assignedDate,
    this.completedDate,
  });

  QazaItem copyWith({
    int? id,
    PrayerName? prayerName,
    int? missedDate,
    QazaStatus? status,
    int? assignedDate,
    int? completedDate,
  }) {
    return QazaItem(
      id: id ?? this.id,
      prayerName: prayerName ?? this.prayerName,
      missedDate: missedDate ?? this.missedDate,
      status: status ?? this.status,
      assignedDate: assignedDate ?? this.assignedDate,
      completedDate: completedDate ?? this.completedDate,
    );
  }

  @override
  String toString() =>
      'QazaItem(id: $id, prayer: ${prayerName.displayName}, missed: $missedDate, status: ${status.dbValue})';
}
