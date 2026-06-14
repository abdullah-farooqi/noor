import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool timezoneFallbackUsed = false;

Future<void> initializeLocalTimeZone() async {
  tzdata.initializeTimeZones();
  timezoneFallbackUsed = false;

  try {
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
  } catch (error, stackTrace) {
    timezoneFallbackUsed = true;
    final fallback = tz.local.name;
    debugPrint(
      'Timezone lookup failed; using fallback "$fallback". '
      'Prayer and reminder times may be incorrect until resolved. '
      'Error: $error',
    );
    if (kDebugMode) {
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
