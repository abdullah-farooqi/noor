import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/widgets/qamar/qamar_controller.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';

void main() {
  final now = DateTime(2026, 6, 12, 14);

  List<PrayerEntry> allDone() => PrayerName.values
      .map(
        (name) => PrayerEntry(
          prayerName: name,
          date: 1,
          status: PrayerStatus.prayedOnTime,
        ),
      )
      .toList();

  test('resolve returns celebrating for prayed action', () {
    final state = QamarController.resolve(
      now: now,
      todayPrayers: const [],
      activePrayer: PrayerName.dhuhr,
      lastAction: LastPrayerAction.prayed,
      isWindowOpen: true,
      allPrayersDone: false,
      isLongAbsence: false,
      isFreshStart: false,
    );
    expect(state, QamarState.celebrating);
  });

  test('resolve returns serene when all prayers done', () {
    final state = QamarController.resolve(
      now: now,
      todayPrayers: allDone(),
      activePrayer: PrayerName.isha,
      lastAction: LastPrayerAction.none,
      isWindowOpen: false,
      allPrayersDone: true,
      isLongAbsence: false,
      isFreshStart: false,
    );
    expect(state, QamarState.serene);
  });

  test('resolve returns patient for long absence', () {
    final state = QamarController.resolve(
      now: now,
      todayPrayers: const [],
      activePrayer: null,
      lastAction: LastPrayerAction.none,
      isWindowOpen: false,
      allPrayersDone: false,
      isLongAbsence: true,
      isFreshStart: false,
    );
    expect(state, QamarState.patient);
  });

  test('resolveCopy returns prayer-specific attentive copy', () {
    final copy = QamarController.resolveCopy(
      state: QamarState.attentive,
      activePrayer: PrayerName.fajr,
    );
    expect(copy, contains('Fajr'));
  });
}
