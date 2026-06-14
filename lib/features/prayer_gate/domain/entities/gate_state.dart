import 'package:noor/core/constants/prayer_constants.dart';

class GateState {
  final bool isActive;
  final PrayerName? prayerName;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final bool graceBypassUsed;
  final bool graceModeEnabled;

  const GateState({
    required this.isActive,
    this.prayerName,
    this.windowStart,
    this.windowEnd,
    this.graceBypassUsed = false,
    this.graceModeEnabled = true,
  });

  const GateState.inactive()
      : isActive = false,
        prayerName = null,
        windowStart = null,
        windowEnd = null,
        graceBypassUsed = false,
        graceModeEnabled = true;

  bool get graceBypassAvailable => graceModeEnabled && !graceBypassUsed;

  GateState copyWith({
    bool? isActive,
    PrayerName? prayerName,
    DateTime? windowStart,
    DateTime? windowEnd,
    bool? graceBypassUsed,
    bool? graceModeEnabled,
  }) {
    return GateState(
      isActive: isActive ?? this.isActive,
      prayerName: prayerName ?? this.prayerName,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      graceBypassUsed: graceBypassUsed ?? this.graceBypassUsed,
      graceModeEnabled: graceModeEnabled ?? this.graceModeEnabled,
    );
  }
}
