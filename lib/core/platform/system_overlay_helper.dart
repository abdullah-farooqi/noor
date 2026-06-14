import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SystemOverlayHelper {
  static const _channel = MethodChannel('com.noor.app/prayer_gate_overlay');

  Future<bool> checkOverlayPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      final allowed = await _channel.invokeMethod<bool>('checkOverlayPermission');
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestOverlayPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestOverlayPermission');
    } catch (_) {}
  }
}
