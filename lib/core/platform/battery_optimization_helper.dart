import 'dart:io';

import 'package:flutter/services.dart';

/// Android-only helper for battery optimization whitelist checks and settings.
class BatteryOptimizationHelper {
  static const _channel = MethodChannel('noor/battery');

  static Future<bool> isIgnoringBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;
    try {
      final result = await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> openBatteryOptimizationSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'openBatteryOptimizationSettings',
      );
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }
}
