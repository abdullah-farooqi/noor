// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as _i163;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:workmanager/workmanager.dart' as _i500;

import '../../features/adhan/data/datasources/adhan_local_datasource.dart'
    as _i475;
import '../../features/adhan/data/repositories/adhan_preference_repository_impl.dart'
    as _i1042;
import '../../features/adhan/domain/repositories/adhan_preference_repository.dart'
    as _i878;
import '../../features/adhan/domain/usecases/get_adhan_preference.dart' as _i11;
import '../../features/adhan/domain/usecases/get_all_adhan_preferences.dart'
    as _i234;
import '../../features/adhan/domain/usecases/trigger_adhan_alarm.dart' as _i811;
import '../../features/adhan/domain/usecases/update_adhan_preference.dart'
    as _i840;
import '../../features/adhan/presentation/bloc/adhan_settings_bloc.dart'
    as _i892;
import '../../features/auth/data/datasources/firebase_auth_datasource.dart'
    as _i393;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/di/auth_module.dart' as _i433;
import '../../features/auth/domain/repositories/i_auth_repository.dart'
    as _i589;
import '../../features/auth/domain/use_cases/continue_as_guest.dart' as _i447;
import '../../features/auth/domain/use_cases/reset_password.dart' as _i508;
import '../../features/auth/domain/use_cases/sign_in_with_email.dart' as _i556;
import '../../features/auth/domain/use_cases/sign_in_with_google.dart' as _i222;
import '../../features/auth/domain/use_cases/sign_out.dart' as _i420;
import '../../features/auth/domain/use_cases/sign_up_with_email.dart' as _i805;
import '../../features/auth/domain/use_cases/watch_auth_state.dart' as _i445;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/background/domain/services/app_maintenance_service.dart'
    as _i821;
import '../../features/background/domain/services/background_task_service.dart'
    as _i738;
import '../../features/dashboard/data/datasources/aladhan_api_client.dart'
    as _i559;
import '../../features/dashboard/data/repositories/prayer_repository_impl.dart'
    as _i174;
import '../../features/dashboard/data/repositories/prayer_times_repository_impl.dart'
    as _i880;
import '../../features/dashboard/domain/repositories/prayer_repository.dart'
    as _i695;
import '../../features/dashboard/domain/repositories/prayer_times_repository.dart'
    as _i164;
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart'
    as _i652;
import '../../features/notifications/data/repositories/notification_repository_impl.dart'
    as _i361;
import '../../features/notifications/domain/repositories/notification_repository.dart'
    as _i367;
import '../../features/notifications/domain/services/adhan_reminder_scheduler.dart'
    as _i939;
import '../../features/notifications/domain/services/notification_action_handler.dart'
    as _i553;
import '../../features/notifications/domain/services/notification_scheduler_service.dart'
    as _i721;
import '../../features/notifications/domain/services/qaza_reminder_scheduler.dart'
    as _i82;
import '../../features/notifications/domain/services/system_reminder_scheduler.dart'
    as _i522;
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart'
    as _i792;
import '../../features/prayer_gate/domain/services/prayer_gate_service.dart'
    as _i800;
import '../../features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart'
    as _i132;
import '../../features/qaza/data/repositories/qaza_repository_impl.dart'
    as _i593;
import '../../features/qaza/domain/repositories/qaza_repository.dart' as _i363;
import '../../features/qaza/presentation/bloc/qaza_bloc.dart' as _i538;
import '../../features/settings/data/repositories/settings_repository_impl.dart'
    as _i955;
import '../../features/settings/domain/repositories/settings_repository.dart'
    as _i674;
import '../../features/settings/presentation/bloc/settings_bloc.dart' as _i585;
import '../database/app_database.dart' as _i982;
import '../platform/system_overlay_helper.dart' as _i472;
import '../services/adhan_alarm_scheduler.dart' as _i886;
import '../services/adhan_audio_service.dart' as _i606;
import '../services/location_service.dart' as _i669;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    final authModule = _$AuthModule();
    gh.factory<_i500.Workmanager>(() => registerModule.workmanager);
    gh.lazySingleton<_i553.NotificationActionHandler>(
        () => _i553.NotificationActionHandler());
    gh.lazySingleton<_i59.FirebaseAuth>(() => authModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => authModule.googleSignIn);
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i163.FlutterLocalNotificationsPlugin>(
        () => registerModule.notificationsPlugin);
    gh.lazySingleton<_i982.AppDatabase>(() => _i982.AppDatabase());
    gh.lazySingleton<_i606.AdhanAudioService>(() => _i606.AdhanAudioService());
    gh.lazySingleton<_i472.SystemOverlayHelper>(
        () => _i472.SystemOverlayHelper());
    gh.lazySingleton<_i367.NotificationRepository>(
        () => _i361.NotificationRepositoryImpl(
              gh<_i163.FlutterLocalNotificationsPlugin>(),
              gh<_i553.NotificationActionHandler>(),
            ));
    gh.lazySingleton<_i559.AladhanApiClient>(
        () => _i559.AladhanApiClient(gh<_i361.Dio>()));
    gh.lazySingleton<_i738.BackgroundTaskService>(
        () => _i738.BackgroundTaskService(gh<_i500.Workmanager>()));
    gh.lazySingleton<_i393.FirebaseAuthDatasource>(
        () => _i393.FirebaseAuthDatasource(
              gh<_i59.FirebaseAuth>(),
              gh<_i116.GoogleSignIn>(),
            ));
    gh.lazySingleton<_i695.PrayerRepository>(
        () => _i174.PrayerRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i475.AdhanLocalDataSource>(
        () => _i475.AdhanLocalDataSourceImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i878.AdhanPreferenceRepository>(() =>
        _i1042.AdhanPreferenceRepositoryImpl(gh<_i475.AdhanLocalDataSource>()));
    gh.lazySingleton<_i674.SettingsRepository>(
        () => _i955.SettingsRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i363.QazaRepository>(
        () => _i593.QazaRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i522.SystemReminderScheduler>(() =>
        _i522.SystemReminderScheduler(gh<_i367.NotificationRepository>()));
    gh.lazySingleton<_i669.LocationService>(
        () => _i669.LocationService(gh<_i674.SettingsRepository>()));
    gh.lazySingleton<_i589.IAuthRepository>(() => _i153.AuthRepositoryImpl(
          gh<_i393.FirebaseAuthDatasource>(),
          gh<_i982.AppDatabase>(),
        ));
    gh.lazySingleton<_i886.AdhanAlarmScheduler>(() => _i886.AdhanAlarmScheduler(
          gh<_i878.AdhanPreferenceRepository>(),
          gh<_i163.FlutterLocalNotificationsPlugin>(),
        ));
    gh.lazySingleton<_i82.QazaReminderScheduler>(
        () => _i82.QazaReminderScheduler(
              gh<_i367.NotificationRepository>(),
              gh<_i695.PrayerRepository>(),
            ));
    gh.factory<_i538.QazaBloc>(
        () => _i538.QazaBloc(gh<_i363.QazaRepository>()));
    gh.lazySingleton<_i234.GetAllAdhanPreferences>(() =>
        _i234.GetAllAdhanPreferences(gh<_i878.AdhanPreferenceRepository>()));
    gh.lazySingleton<_i811.TriggerAdhanAlarm>(
        () => _i811.TriggerAdhanAlarm(gh<_i878.AdhanPreferenceRepository>()));
    gh.lazySingleton<_i840.UpdateAdhanPreference>(() =>
        _i840.UpdateAdhanPreference(gh<_i878.AdhanPreferenceRepository>()));
    gh.lazySingleton<_i11.GetAdhanPreference>(
        () => _i11.GetAdhanPreference(gh<_i878.AdhanPreferenceRepository>()));
    gh.lazySingleton<_i164.PrayerTimesRepository>(
        () => _i880.PrayerTimesRepositoryImpl(
              gh<_i982.AppDatabase>(),
              gh<_i559.AladhanApiClient>(),
              gh<_i674.SettingsRepository>(),
            ));
    gh.factory<_i892.AdhanSettingsBloc>(() => _i892.AdhanSettingsBloc(
          gh<_i234.GetAllAdhanPreferences>(),
          gh<_i840.UpdateAdhanPreference>(),
          gh<_i878.AdhanPreferenceRepository>(),
        ));
    gh.lazySingleton<_i939.AdhanReminderScheduler>(
        () => _i939.AdhanReminderScheduler(
              gh<_i367.NotificationRepository>(),
              gh<_i164.PrayerTimesRepository>(),
              gh<_i886.AdhanAlarmScheduler>(),
            ));
    gh.factory<_i447.ContinueAsGuest>(
        () => _i447.ContinueAsGuest(gh<_i589.IAuthRepository>()));
    gh.factory<_i420.SignOut>(() => _i420.SignOut(gh<_i589.IAuthRepository>()));
    gh.factory<_i805.SignUpWithEmail>(
        () => _i805.SignUpWithEmail(gh<_i589.IAuthRepository>()));
    gh.factory<_i445.WatchAuthState>(
        () => _i445.WatchAuthState(gh<_i589.IAuthRepository>()));
    gh.factory<_i508.ResetPassword>(
        () => _i508.ResetPassword(gh<_i589.IAuthRepository>()));
    gh.factory<_i556.SignInWithEmail>(
        () => _i556.SignInWithEmail(gh<_i589.IAuthRepository>()));
    gh.factory<_i222.SignInWithGoogle>(
        () => _i222.SignInWithGoogle(gh<_i589.IAuthRepository>()));
    gh.factory<_i797.AuthBloc>(() => _i797.AuthBloc(
          gh<_i445.WatchAuthState>(),
          gh<_i556.SignInWithEmail>(),
          gh<_i805.SignUpWithEmail>(),
          gh<_i222.SignInWithGoogle>(),
          gh<_i447.ContinueAsGuest>(),
          gh<_i420.SignOut>(),
          gh<_i508.ResetPassword>(),
          gh<_i674.SettingsRepository>(),
        ));
    gh.lazySingleton<_i800.PrayerGateService>(() => _i800.PrayerGateService(
          gh<_i674.SettingsRepository>(),
          gh<_i695.PrayerRepository>(),
          gh<_i164.PrayerTimesRepository>(),
        ));
    gh.lazySingleton<_i721.NotificationSchedulerService>(
        () => _i721.NotificationSchedulerService(
              gh<_i367.NotificationRepository>(),
              gh<_i939.AdhanReminderScheduler>(),
              gh<_i82.QazaReminderScheduler>(),
              gh<_i522.SystemReminderScheduler>(),
              gh<_i886.AdhanAlarmScheduler>(),
            ));
    gh.lazySingleton<_i132.PrayerGateBloc>(() => _i132.PrayerGateBloc(
          gh<_i800.PrayerGateService>(),
          gh<_i695.PrayerRepository>(),
        ));
    gh.factory<_i792.OnboardingBloc>(() => _i792.OnboardingBloc(
          gh<_i674.SettingsRepository>(),
          gh<_i363.QazaRepository>(),
          gh<_i695.PrayerRepository>(),
          gh<_i164.PrayerTimesRepository>(),
          gh<_i721.NotificationSchedulerService>(),
          gh<_i738.BackgroundTaskService>(),
          gh<_i393.FirebaseAuthDatasource>(),
        ));
    gh.factory<_i585.SettingsBloc>(() => _i585.SettingsBloc(
          gh<_i674.SettingsRepository>(),
          gh<_i721.NotificationSchedulerService>(),
        ));
    gh.lazySingleton<_i821.AppMaintenanceService>(
        () => _i821.AppMaintenanceService(
              gh<_i695.PrayerRepository>(),
              gh<_i674.SettingsRepository>(),
              gh<_i721.NotificationSchedulerService>(),
            ));
    gh.factory<_i652.DashboardBloc>(() => _i652.DashboardBloc(
          gh<_i695.PrayerRepository>(),
          gh<_i164.PrayerTimesRepository>(),
          gh<_i674.SettingsRepository>(),
          gh<_i821.AppMaintenanceService>(),
          gh<_i721.NotificationSchedulerService>(),
          gh<_i738.BackgroundTaskService>(),
        ));
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}

class _$AuthModule extends _i433.AuthModule {}
