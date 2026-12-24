import 'package:noor/core/platform/keep_awake.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:noor/core/bootstrap/app_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/utils/timezone_helper.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';
import 'package:noor/firebase_options.dart';

class AppBootstrapResult {
  const AppBootstrapResult({
    required this.router,
    required this.authBloc,
    required this.prayerGateBloc,
  });

  final GoRouter router;
  final AuthBloc authBloc;
  final PrayerGateBloc prayerGateBloc;
}

Future<AppBootstrapResult> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run independent init tasks in parallel to minimize startup time.
  // Firebase.initializeApp must complete first (FirebaseAppCheck depends on it),
  // but timezone init and orientation lock can run concurrently.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Run remaining independent tasks in parallel:
  // - FirebaseAppCheck.activate is slow (PlayIntegrity network round-trip) — fire it
  //   but do NOT await it; the app functions fine while it completes in background.
  // - Timezone init and orientation lock have no inter-dependencies.
  unawaited(
    FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
      providerApple: const AppleAppAttestProvider(),
    ),
  );

  await Future.wait([
    initializeLocalTimeZone(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  ]);

  configureDependencies();

  // Warm up the DB.
  await getIt<AppDatabase>().customSelect('SELECT 1').get();

  final authBloc = getIt<AuthBloc>()..add(AuthStarted());
  final prayerGateBloc = getIt<PrayerGateBloc>()..add(PrayerGateStarted());
  final router = createAppRouter(
    prayerGateBloc: prayerGateBloc,
    authBloc: authBloc,
  );
  final actions = getIt<NotificationActionHandler>();
  actions.onNavigate = router.go;
  // A tap, or the adhan's full-screen alarm, may have started the app.
  final launch = await getIt<FlutterLocalNotificationsPlugin>()
      .getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp ?? false) {
    actions.launchRoute = actions.routeFor(
      launch!.notificationResponse?.payload,
    );
  }

  // Signed out or data cleared: no reminders or app blocking may carry on.
  authBloc.stream.where((s) => s is AuthUnauthenticated).listen((_) {
    unawaited(getIt<PrayerGateAlarmScheduler>().cancelAll());
    unawaited(KeepAwake.set(false));
    unawaited(
      getIt<NotificationSchedulerService>().configureNotifications(
        SettingsEntity.empty().copyWith(notificationsEnabled: false),
        requestPermission: false,
      ),
    );
  });

  unawaited(getIt<BackgroundTaskService>().initializeAndRegister());

  // Reminders are rebuilt whenever the app comes up, on any screen: the phone
  // may have dropped them while it was closed.
  Future<void> rearm() =>
      getIt<AppMaintenanceService>().runAppOpenMaintenance();

  unawaited(rearm());
  AppLifecycleListener(onResume: () => unawaited(rearm()));

  return AppBootstrapResult(
    router: router,
    authBloc: authBloc,
    prayerGateBloc: prayerGateBloc,
  );
}
