import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/widgets/qamar/qamar_interaction.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';

void main() {
  group('QamarInteraction', () {
    test('tapFlashCopy returns emoji for idle tap', () {
      expect(
        QamarInteraction.tapFlashCopy(QamarState.idle),
        '🌙',
      );
    });

    test('tapFlashCopy returns serene affirmation', () {
      expect(
        QamarInteraction.tapFlashCopy(QamarState.serene),
        'Alhamdulillah. 🌕',
      );
    });

    test('tapFlashCopy returns patient welcome', () {
      expect(
        QamarInteraction.tapFlashCopy(QamarState.patient),
        'Welcome back. 🌙',
      );
    });

    test('tapFlashCopy uses attentive prayer copy when window open', () {
      final copy = QamarInteraction.tapFlashCopy(
        QamarState.attentive,
        activePrayer: PrayerName.asr,
      );
      expect(copy, contains('Asr'));
    });
  });
}
