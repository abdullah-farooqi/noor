import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/background/domain/services/background_task_names.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void nurWorkmanagerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();
      tz.initializeTimeZones();

      if (!getIt.isRegistered<AppMaintenanceService>()) {
        configureDependencies();
      }

      switch (taskName) {
        case heartbeatTaskName:
        case watchdogTaskName:
        case autoMarkTaskName:
          final result = await getIt<AppMaintenanceService>()
              .runAppOpenMaintenance();
          return result.isRight();
        default:
          return true;
      }
    } catch (_) {
      return false;
    }
  });
}
