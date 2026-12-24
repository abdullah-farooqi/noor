import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android: keeps the app from being frozen, so the adhan is not held back.
/// The native side owns the on/off state.
class KeepAwake {
  static const _channel = MethodChannel('noor/keep_alive');

  /// Bumped whenever the switch is changed, so other screens can look again.
  static final changes = ValueNotifier<int>(0);

  /// Whether this phone is one that is known to freeze closed apps.
  static Future<bool> isNeeded() => _call('isNeeded');

  static Future<bool> isOn() => _call('isOn');

  /// Returns whether it is now on. It stays off without the overlay permission.
  static Future<bool> set(bool on) async {
    final result = await _call('set', on);
    changes.value++;
    return result;
  }

  static Future<bool> _call(String method, [Object? argument]) async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(method, argument) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // The channel lives in MainActivity, so background isolates have none.
      return false;
    }
  }
}
