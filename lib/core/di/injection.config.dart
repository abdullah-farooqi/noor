// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as _i163;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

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
import '../../features/notifications/data/repositories/notification_repository_impl.dart'
    as _i361;
import '../../features/notifications/domain/repositories/notification_repository.dart'
    as _i367;
import '../../features/qaza/data/repositories/qaza_repository_impl.dart'
    as _i593;
import '../../features/qaza/domain/repositories/qaza_repository.dart' as _i363;
import '../../features/settings/data/repositories/settings_repository_impl.dart'
    as _i955;
import '../../features/settings/domain/repositories/settings_repository.dart'
    as _i674;
import '../database/app_database.dart' as _i982;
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
    gh.lazySingleton<_i982.AppDatabase>(() => _i982.AppDatabase());
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i163.FlutterLocalNotificationsPlugin>(
        () => registerModule.notificationsPlugin);
    gh.lazySingleton<_i559.AladhanApiClient>(
        () => _i559.AladhanApiClient(gh<_i361.Dio>()));
    gh.lazySingleton<_i367.NotificationRepository>(() =>
        _i361.NotificationRepositoryImpl(
            gh<_i163.FlutterLocalNotificationsPlugin>()));
    gh.lazySingleton<_i695.PrayerRepository>(
        () => _i174.PrayerRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i674.SettingsRepository>(
        () => _i955.SettingsRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i363.QazaRepository>(
        () => _i593.QazaRepositoryImpl(gh<_i982.AppDatabase>()));
    gh.lazySingleton<_i164.PrayerTimesRepository>(
        () => _i880.PrayerTimesRepositoryImpl(
              gh<_i982.AppDatabase>(),
              gh<_i559.AladhanApiClient>(),
              gh<_i674.SettingsRepository>(),
            ));
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
