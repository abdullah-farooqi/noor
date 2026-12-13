import 'package:noor/core/constants/prayer_constants.dart';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/features/prayer_gate/domain/entities/app_info.dart';

enum OverlayActionType { prayed, qaza, missed, dismiss }

class OverlayAction {
  final OverlayActionType type;

  final PrayerName? prayer;

  const OverlayAction(this.type, [this.prayer]);

  static OverlayAction? fromMap(Map<dynamic, dynamic> map) {
    final raw = map['action'] as String?;
    final type = switch (raw) {
      'prayed' => OverlayActionType.prayed,
      'qaza' => OverlayActionType.qaza,
      'missed' => OverlayActionType.missed,
      'dismiss' => OverlayActionType.dismiss,
      _ => null,
    };
    if (type == null) return null;
    final name = map['prayerName'] as String?;
    return OverlayAction(
      type,
      name == null || name.isEmpty ? null : PrayerName.fromDb(name),
    );
  }
}

@lazySingleton
class PrayerGatePlatform {
  static const _channel = MethodChannel('com.noor.app/prayer_gate_overlay');
  static const _events = EventChannel(
    'com.noor.app/prayer_gate_overlay_events',
  );

  Stream<OverlayAction> watchOverlayActions() {
    if (!Platform.isAndroid) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .map((event) {
          if (event is Map) {
            return OverlayAction.fromMap(event);
          }
          return null;
        })
        .where((action) => action != null)
        .cast<OverlayAction>();
  }

  Future<bool> checkOverlayPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      final allowed = await _channel.invokeMethod<bool>(
        'checkOverlayPermission',
      );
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

  Future<bool> checkUsageStatsPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      final allowed = await _channel.invokeMethod<bool>(
        'checkUsageStatsPermission',
      );
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestUsageStatsPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestUsageStatsPermission');
    } catch (_) {}
  }

  Future<List<AppInfo>> getInstalledApps() async {
    if (!Platform.isAndroid) return const [];
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(
        'getInstalledApps',
      );
      if (result == null) return const [];
      return result
          .map((entry) {
            final map = Map<String, dynamic>.from(entry as Map);
            return AppInfo(
              packageName: map['packageName'] as String? ?? '',
              displayName: map['displayName'] as String? ?? '',
              icon: map['icon'] as Uint8List?,
            );
          })
          .where((app) => app.packageName.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> startMonitoring({
    required List<String> blockedPackages,
    required String prayerName,
    required bool graceBypassAvailable,
  }) async {
    if (!Platform.isAndroid) return;
    if (blockedPackages.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('startMonitoring', {
        'blockedPackages': blockedPackages,
        'prayerName': prayerName,
        'graceBypassAvailable': graceBypassAvailable,
      });
    } catch (_) {}
  }

  Future<void> stopMonitoring() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('stopMonitoring');
    } catch (_) {}
  }

  /// Schedules a native AlarmManager START alarm at [windowStart] and a STOP
  /// alarm at [windowEnd] for the given prayer.  Fires even when the Flutter
  /// engine is not running.
  ///
  /// [dayOffset] distinguishes today (0) from tomorrow (1) so that PendingIntent
  /// request codes never collide across days (Bug 1).
  Future<void> scheduleGateWindow({
    required String prayerName,
    required int dayOffset,
    required DateTime windowStart,
    required DateTime windowEnd,
    required List<String> blockedPackages,
    required bool graceBypassAvailable,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('scheduleGateWindow', {
        'prayerName': prayerName,
        'dayOffset': dayOffset,
        'startMs': windowStart.millisecondsSinceEpoch,
        'endMs': windowEnd.millisecondsSinceEpoch,
        'blockedPackages': blockedPackages,
        'graceBypassAvailable': graceBypassAvailable,
      });
    } on PlatformException catch (e) {
      // Exact-alarm permission revoked. Reminders must still be rescheduled.
      debugPrint('scheduleGateWindow failed [${e.code}]: ${e.message}');
    } on MissingPluginException {
      // Background isolate: the channel exists only inside MainActivity.
      debugPrint('scheduleGateWindow unavailable in background');
    }
  }

  /// Cancels the START and STOP AlarmManager alarms for a single prayer.
  Future<void> cancelGateWindow(String prayerName) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('cancelGateWindow', {
        'prayerName': prayerName,
      });
    } catch (_) {}
  }

  /// Cancels AlarmManager gate alarms for all five daily prayers.
  Future<void> cancelAllGateWindows() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('cancelAllGateWindows');
    } catch (_) {}
  }
}
