import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:noor/features/background/domain/services/background_task_dispatcher.dart';
import 'package:noor/features/background/domain/services/background_task_names.dart';
import 'package:workmanager/workmanager.dart';

@lazySingleton
class BackgroundTaskService {
  final Workmanager _workmanager;

  BackgroundTaskService(this._workmanager);

  Future<void> initializeAndRegister() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;

    await _workmanager.initialize(nurWorkmanagerCallbackDispatcher);
    await registerMaintenanceTasks();
  }

  Future<void> registerMaintenanceTasks() async {
    await _workmanager.registerPeriodicTask(
      heartbeatTaskName,
      heartbeatTaskName,
      frequency: const Duration(hours: 8),
      initialDelay: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );

    await _workmanager.registerPeriodicTask(
      watchdogTaskName,
      watchdogTaskName,
      frequency: const Duration(hours: 6),
      initialDelay: const Duration(minutes: 30),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );

    await _workmanager.registerPeriodicTask(
      autoMarkTaskName,
      autoMarkTaskName,
      frequency: const Duration(hours: 6),
      initialDelay: const Duration(hours: 1),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }
}
