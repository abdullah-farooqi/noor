import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';

/// Routes notification taps to the dashboard and optional prayer logging.
@lazySingleton
class NotificationActionHandler {
  String? _pendingRoute;
  PrayerName? _pendingPrayer;
  void Function(String route)? onNavigate;

  String? get pendingRoute => _pendingRoute;
  PrayerName? get pendingPrayer => _pendingPrayer;

  void handlePayload(String? payload) {
    _pendingRoute = null;
    _pendingPrayer = null;

    if (payload == null || payload.isEmpty) {
      _pendingRoute = '/dashboard';
      onNavigate?.call(_pendingRoute!);
      return;
    }

    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      _pendingRoute = data['route'] as String? ?? '/dashboard';
      final prayerRaw = data['prayer'] as String?;
      if (prayerRaw != null) {
        _pendingPrayer = PrayerName.fromDb(prayerRaw);
      }
    } catch (_) {
      _pendingRoute = '/dashboard';
    }

    onNavigate?.call(_pendingRoute ?? '/dashboard');
  }

  void consumePendingForDashboard(DashboardBloc bloc) {
    final prayer = _pendingPrayer;
    _pendingPrayer = null;
    _pendingRoute = null;

    if (prayer != null) {
      bloc.add(
        LogPrayerEvent(
          prayerName: prayer,
          status: PrayerStatus.prayedOnTime,
        ),
      );
    }
  }

  void clear() {
    _pendingRoute = null;
    _pendingPrayer = null;
  }
}
