import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/background/domain/services/background_task_names.dart';
import 'package:noor/core/utils/timezone_helper.dart';
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void nurWorkmanagerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();
      await initializeLocalTimeZone();

      if (!getIt.isRegistered<AppMaintenanceService>()) {
        configureDependencies();
      }

      final maintenance = getIt<AppMaintenanceService>();
      switch (taskName) {
        case heartbeatTaskName:
          final result = await maintenance.runHeartbeatMaintenance();
          return result.isRight();
        case watchdogTaskName:
          final result = await maintenance.runWatchdogMaintenance();
          return result.isRight();
        case autoMarkTaskName:
          final result = await maintenance.runAutoMarkMaintenance();
          return result.isRight();
        case dailyPlanTaskName:
          final result = await maintenance.runDailyPlanMaintenance();
          return result.isRight();
        default:
          return true;
      }
    } catch (_) {
      return false;
    }
  });
}
