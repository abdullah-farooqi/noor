import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/bootstrap/app_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/services/adhan_alarm_ring_handler.dart';
import 'package:noor/core/utils/timezone_helper.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';
import 'package:noor/firebase_options.dart';

class AppBootstrapResult {
  const AppBootstrapResult({
    required this.router,
    required this.prayerGateBloc,
  });

  final GoRouter router;
  final PrayerGateBloc prayerGateBloc;
}

Future<AppBootstrapResult> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeLocalTimeZone();
  configureDependencies();

  await getIt<AppDatabase>().customSelect('SELECT 1').get();

  final prayerGateBloc = getIt<PrayerGateBloc>()..add(PrayerGateStarted());
  final router = createAppRouter(prayerGateBloc: prayerGateBloc);
  getIt<NotificationActionHandler>().onNavigate = router.go;

  await Alarm.init();
  setupAdhanAlarmRingListener(router);

  unawaited(getIt<BackgroundTaskService>().initializeAndRegister());

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  return AppBootstrapResult(
    router: router,
    prayerGateBloc: prayerGateBloc,
  );
}
