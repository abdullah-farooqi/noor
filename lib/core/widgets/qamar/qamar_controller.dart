import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';

/// Maps DashboardBloc data to QamarState + copy.
/// This is the "LAYER 2" controller described in the Mascot Design Doc §5.2.
///
/// When the official `.riv` file is integrated, this class remains identical —
/// only the render layer in QamarWidget switches from CustomPainter to Rive.
class QamarController {
  /// Derive the appropriate QamarState from dashboard data.
  static QamarState resolve({
    required DateTime now,
    required List<PrayerEntry> todayPrayers,
    required PrayerName? activePrayer,
    required LastPrayerAction lastAction,
    required bool isWindowOpen,
    required bool allPrayersDone,
    required bool isLongAbsence,
    required bool isFreshStart,
  }) {
    // Fresh start takes priority (Sunday reset animation)
    if (isFreshStart) return QamarState.freshStart;

    // Transient action states (fired momentarily, caller manages duration)
    if (lastAction == LastPrayerAction.prayed) return QamarState.celebrating;
    if (lastAction == LastPrayerAction.qaza) return QamarState.warmApproval;
    if (lastAction == LastPrayerAction.missed) return QamarState.compassionate;

    // All complete — peaceful serene state
    if (allPrayersDone) return QamarState.serene;

    // Long absence — patient, dignified (NOT sad/dead)
    if (isLongAbsence) return QamarState.patient;

    // Active prayer window — attentive gold
    if (isWindowOpen) return QamarState.attentive;

    // Time-of-day base states
    return _timeOfDayState(now);
  }

  /// Determine background time-of-day state per Mascot Design Doc §3.2.
  static QamarState _timeOfDayState(DateTime now) {
    final hour = now.hour;
    // Pre-dawn: 0:00–4:59 → fajrDawn (pale blue-white, stayed up / early riser)
    if (hour < 5) return QamarState.fajrDawn;
    // Sunrise through Maghrib (~17:30 average) → daytime
    if (hour < 18) return QamarState.daytime;
    // After Maghrib → night (moon's domain, richer gold)
    return QamarState.night;
  }

  /// Return the correct copy for the current state + context.
  static String resolveCopy({
    required QamarState state,
    required PrayerName? activePrayer,
    int rotationIndex = 0,
  }) {
    if (state == QamarState.attentive && activePrayer != null) {
      return QamarCopyLibrary.getAttentiveCopy(activePrayer);
    }
    return QamarCopyLibrary.getCopy(state, rotationIndex: rotationIndex);
  }
}

/// The last action the user performed on a prayer — drives Qamar's transient state.
enum LastPrayerAction { none, prayed, qaza, missed, reset }
