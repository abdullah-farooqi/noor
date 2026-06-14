import 'dart:async';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:noor/features/adhan/domain/entities/adhan_preference.dart';
import 'package:noor/core/services/adhan_platform_channel.dart';
import 'package:noor/core/services/adhan_alarm_scheduler.dart';
import 'package:noor/core/di/injection.dart';

@lazySingleton
class AdhanAudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _safetyTimer;
  Timer? _vibrationTimer;
  bool _isPlaying = false;
  AdhanPreference? _activePreference;
  int _snoozeCount = 0;

  bool get isPlaying => _isPlaying;
  AdhanPreference? get activePreference => _activePreference;
  int get snoozeCount => _snoozeCount;

  /// Call this when the adhan alarm fires. Returns true if playback started.
  Future<bool> playAdhan(AdhanPreference pref, {int? alarmId}) async {
    if (_isPlaying) return false;
    _activePreference = pref;
    _isPlaying = true;

    if (alarmId != null && alarmId > 1100) {
      _snoozeCount++;
    } else {
      _snoozeCount = 0;
    }

    try {
      // 1. Enable screen wakelock so screen stays bright
      await WakelockPlus.enable();

      // 2. ANDROID: Set audio stream to STREAM_ALARM via platform channel
      await AdhanPlatformChannel.setAudioStreamToAlarm();

      // 3. Configure player volume (0.0 to 1.0)
      await _audioPlayer.setVolume(pref.volume);

      // 4. Load audio asset
      final assetPath = pref.audioVariant.assetPath;
      if (assetPath.isNotEmpty) {
        await _audioPlayer.setAsset(assetPath);
        await _audioPlayer.play();
      }

      // 5. Start safety timer (10 mins hard limit)
      _safetyTimer = Timer(const Duration(minutes: 10), () {
        stopAdhan();
      });

      // 6. Handle device vibration loop if enabled
      if (pref.vibrateEnabled) {
        _startVibrationLoop();
      }

      return true;
    } catch (_) {
      await stopAdhan();
      return false;
    }
  }

  /// Stops current alarm playback, releases wakelock, and resets audio focus.
  Future<void> stopAdhan() async {
    _isPlaying = false;
    _activePreference = null;
    _snoozeCount = 0;
    _safetyTimer?.cancel();
    _vibrationTimer?.cancel();

    try {
      await _audioPlayer.stop();
      await WakelockPlus.disable();
      await AdhanPlatformChannel.releaseAudioFocus();
    } catch (_) {}
  }

  /// Snoozes the current alarm. Relies on AdhanAlarmScheduler.
  Future<void> snooze() async {
    if (_activePreference == null) return;
    final pref = _activePreference!;
    final prayerName = pref.prayerName;
    final duration = pref.snoozeDurationMinutes;

    await stopAdhan();

    // Re-schedule the alarm after snooze duration
    // Uses the AdhanAlarmScheduler
    await getIt<AdhanAlarmScheduler>().scheduleSnooze(
      prayerName: prayerName,
      snoozeDuration: Duration(minutes: duration),
    );
  }

  void _startVibrationLoop() {
    _vibrationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }
      HapticFeedback.vibrate();
    });
  }
}
