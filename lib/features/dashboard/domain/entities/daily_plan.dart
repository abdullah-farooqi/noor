import 'package:noor/features/qaza/domain/entities/qaza_item.dart';

/// Domain entity representing the daily prayer and Qaza recovery plan.
class DailyPlan {
  final String?
  currentPrayer; // Display name of the current active prayer window
  final List<QazaItem> qazaItems; // Assigned Qaza items for today
  final int totalItems; // currentPrayer (1) + qazaItems.length
  final int completedItems; // How many have been logged so far today

  const DailyPlan({
    this.currentPrayer,
    required this.qazaItems,
    required this.totalItems,
    required this.completedItems,
  });

  bool get allCompleted => completedItems >= totalItems && totalItems > 0;

  DailyPlan copyWith({
    String? currentPrayer,
    List<QazaItem>? qazaItems,
    int? totalItems,
    int? completedItems,
  }) {
    return DailyPlan(
      currentPrayer: currentPrayer ?? this.currentPrayer,
      qazaItems: qazaItems ?? this.qazaItems,
      totalItems: totalItems ?? this.totalItems,
      completedItems: completedItems ?? this.completedItems,
    );
  }

  @override
  String toString() =>
      'DailyPlan(current: $currentPrayer, qaza: ${qazaItems.length}, $completedItems/$totalItems done)';
}
