import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/widgets/qamar/qamar_controller.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';

/// Tap and haptic responses per Mascot Design Doc §9.1.
class QamarInteraction {
  static String tapFlashCopy(
    QamarState state, {
    PrayerName? activePrayer,
    int rotationIndex = 0,
  }) {
    return switch (state) {
      QamarState.attentive when activePrayer != null =>
        QamarController.resolveCopy(
          state: state,
          activePrayer: activePrayer,
          rotationIndex: rotationIndex,
        ),
      QamarState.serene => 'Alhamdulillah. 🌕',
      QamarState.patient => 'Welcome back. 🌙',
      QamarState.celebrating ||
      QamarState.warmApproval ||
      QamarState.compassionate ||
      QamarState.freshStart => QamarCopyLibrary.getCopy(
        state,
        rotationIndex: rotationIndex,
      ),
      _ => QamarCopyLibrary.getTapCopy(state),
    };
  }

  static void performTapHaptic(QamarState state) {
    if (state == QamarState.serene) {
      HapticsHelper.lightImpact();
    } else {
      HapticsHelper.selectionClick();
    }
  }

  static void performLongPressHaptic() {
    HapticsHelper.mediumImpact();
  }
}
