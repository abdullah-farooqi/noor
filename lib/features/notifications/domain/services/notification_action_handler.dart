import 'dart:convert';

import 'package:injectable/injectable.dart';

/// Routes notification taps. A tap never logs a prayer: reminders also fire
/// before prayer time, so only the user's own tap on a card records one.
@lazySingleton
class NotificationActionHandler {
  void Function(String route)? onNavigate;

  /// Set when a notification launched the app; the splash screen opens it.
  String? launchRoute;

  String routeFor(String? payload) {
    var route = '/dashboard';
    if (payload != null && payload.isNotEmpty) {
      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        route = data['route'] as String? ?? route;
      } on FormatException {
        // Unknown payload: the dashboard is the safe destination.
      }
    }
    return route;
  }

  void handlePayload(String? payload) => onNavigate?.call(routeFor(payload));
}
