import 'dart:convert';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';

/// The "Did you pray?" notification and its "Yes" button.
const String prayedActionId = 'prayed';

int checkInId(int epochDay, PrayerName prayer) =>
    1000000 + epochDay * 10 + prayer.notificationIdOffset;

String checkInPayload(int epochDay, PrayerName prayer) =>
    jsonEncode({'prayer': prayer.dbValue, 'day': epochDay});

/// Logs the prayer named by a check-in payload, on the day it was asked about.
Future<void> logFromCheckIn(
  String? payload,
  PrayerRepository repository,
) async {
  final PrayerName prayer;
  final int day;
  try {
    final data = jsonDecode(payload ?? '') as Map<String, dynamic>;
    prayer = PrayerName.fromDb(data['prayer'] as String);
    day = data['day'] as int;
  } catch (e) {
    debugPrint('Unreadable check-in payload: $e');
    return;
  }
  final result = await repository.logPrayer(
    prayerName: prayer,
    status: PrayerStatus.prayedOnTime,
    method: LogMethod.manual,
    forDay: dateFromEpochDay(day),
  );
  // The prayer stays unlogged, so the app asks again when opened.
  result.mapLeft((f) => debugPrint('Check-in was not saved: $f'));
}

/// Android runs this in its own isolate, so the app need not open.
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  if (response.actionId != prayedActionId) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  if (!getIt.isRegistered<PrayerRepository>()) configureDependencies();
  await logFromCheckIn(response.payload, getIt<PrayerRepository>());
}
