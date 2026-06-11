import 'dart:math';
import 'package:noor/core/constants/prayer_constants.dart';

/// All 12 Qamar emotional states mapped 1:1 to the Mascot Design Document states.
/// These names match the Rive state machine state names for future `.riv` integration.
enum QamarState {
  idle, // qamar_idle — cool silver, between prayers
  attentive, // qamar_attentive — warm gold, prayer window open
  celebrating, // qamar_celebrating — bright gold burst, just prayed
  warmApproval, // qamar_warm_approval — qaza logged
  compassionate, // qamar_compassionate — missed logged, empathetic
  serene, // qamar_serene — all prayers complete, peaceful
  fajrDawn, // qamar_fajr_dawn — pre-dawn hour, pale blue-white
  daytime, // qamar_daytime — silver-white, sun hours
  night, // qamar_night — richer gold, moon's domain
  freshStart, // qamar_fresh_start — Sunday reset, crisp white
  patient, // qamar_patient — long absence (NOT sad — waiting patiently)
  welcome, // qamar_welcome — onboarding first screen, warm bright
}

/// Copy lines associated with each Qamar state, per Mascot Design Doc §8.
/// Each list entry is one rotation — shown in order, cycling on repeat taps.
class QamarCopyLibrary {
  static const Map<QamarState, List<String>> _copies = {
    QamarState.idle: ['', ''],
    QamarState.attentive: [
      // Overridden per prayer name; see getAttentiveCopy()
      "I'm here whenever you're ready. 🌙",
    ],
    QamarState.celebrating: [
      "Prayed 🌙 Alhamdulillah.",
      "That's one. ✨",
      "Subhanallah. You showed up.",
      "Done. One step forward. 🌕",
    ],
    QamarState.warmApproval: [
      "Qaza done. One more step on the path. 🤲",
      "Making it up. That's all that matters. 🌙",
      "Every Qaza logged is a door opening.",
    ],
    QamarState.compassionate: [
      "That's okay. We'll keep a spot for it. 🌙",
      "No rush. Tomorrow is new.",
      "It's written. No guilt needed here.",
    ],
    QamarState.serene: [
      "All done for today. As-salāmu ʿalaykum. 🌕",
      "Rest well. See you for Fajr. 🌙",
      "Today was good. Alhamdulillah.",
    ],
    QamarState.fajrDawn: [
      "The night is still here. Fajr is coming. 🌙",
      "This is the quiet hour. You made it.",
    ],
    QamarState.daytime: [''],
    QamarState.night: [''],
    QamarState.freshStart: [
      "Fresh start. This week is yours. 🌙",
      "Last week is gone. Only today exists now.",
      "One prayer. That's all this week needs to be.",
    ],
    QamarState.patient: [
      "You're back. No explanations needed. 🌙",
      "I kept your spot. Whenever you're ready.",
      "Welcome back. One prayer at a time.",
    ],
    QamarState.welcome: [
      "Welcome. It's okay if you've missed prayers.",
      "You're not broken. I'm Qamar. I'm here. 🌙",
    ],
  };

  /// Get copy for a state (cycling through options).
  static String getCopy(QamarState state, {int rotationIndex = 0}) {
    final list = _copies[state] ?? [''];
    if (list.isEmpty || (list.length == 1 && list[0].isEmpty)) return '';
    return list[rotationIndex % list.length];
  }

  /// Per-prayer attentive copy (prayer window open).
  static String getAttentiveCopy(PrayerName prayer) {
    return switch (prayer) {
      PrayerName.fajr => "Fajr is here. I kept the light on for you. 🌙",
      PrayerName.dhuhr => "Dhuhr time. Step away for a moment. 🌙",
      PrayerName.asr => "Asr is ready. One prayer. That's enough. 🌙",
      PrayerName.maghrib =>
        "Maghrib. The day is closing. End it with peace. 🌙",
      PrayerName.isha =>
        "Isha is calling. Start small. Two rak'ahs is a win. 🌙",
    };
  }

  /// Tap-interaction copy (brief, per state).
  static String getTapCopy(QamarState state) {
    return switch (state) {
      QamarState.idle => "🌙",
      QamarState.attentive => "I'm here whenever you're ready. 🌙",
      QamarState.serene => "Alhamdulillah. 🌕",
      QamarState.patient => "Welcome back. 🌙",
      _ => "🌙",
    };
  }

  static final Random _rand = Random();

  /// Random index for cycling through options.
  static int randomIndex(QamarState state) {
    final list = _copies[state] ?? [''];
    return _rand.nextInt(max(list.length, 1));
  }
}
