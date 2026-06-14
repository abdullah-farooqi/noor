enum QazaCalendarDayKind {
  none,
  pending,
  assigned,
  completed,
  mixed,
}

class QazaCalendarDaySummary {
  final int epochDay;
  final int pendingCount;
  final int assignedCount;
  final int completedCount;

  const QazaCalendarDaySummary({
    required this.epochDay,
    this.pendingCount = 0,
    this.assignedCount = 0,
    this.completedCount = 0,
  });

  bool get hasActivity =>
      pendingCount > 0 || assignedCount > 0 || completedCount > 0;

  QazaCalendarDayKind get kind {
    final activeKinds = [
      if (pendingCount > 0) QazaCalendarDayKind.pending,
      if (assignedCount > 0) QazaCalendarDayKind.assigned,
      if (completedCount > 0) QazaCalendarDayKind.completed,
    ];
    if (activeKinds.isEmpty) return QazaCalendarDayKind.none;
    if (activeKinds.length == 1) return activeKinds.first;
    return QazaCalendarDayKind.mixed;
  }
}
