import 'package:flutter/services.dart';

class AdhanPlatformChannel {
  static const MethodChannel _channel = MethodChannel('com.noor.adhan/alarm');

  /// Requests the Android audio stream to be set to STREAM_ALARM (alarm volume).
  static Future<void> setAudioStreamToAlarm() async {
    try {
      await _channel.invokeMethod('setAudioStreamToAlarm');
    } on PlatformException catch (_) {
      // Fallback: ignore native volume routing on non-Android / failed calls
    }
  }

  /// Releases audio focus and resets routing.
  static Future<void> releaseAudioFocus() async {
    try {
      await _channel.invokeMethod('releaseAudioFocus');
    } on PlatformException catch (_) {
      // Fallback
    }
  }
}
