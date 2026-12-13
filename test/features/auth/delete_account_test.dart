import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/errors/failures.dart';
import 'package:noor/features/auth/domain/use_cases/delete_account.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';

class _Settings extends Mock implements SettingsRepository {}

class _Notifications extends Mock implements NotificationSchedulerService {}

class _Alarms extends Mock implements PrayerGateAlarmScheduler {}

class _Delete extends Mock implements DeleteAccount {}

void main() {
  late _Settings settings;
  late _Notifications notifications;
  late _Alarms alarms;
  late _Delete delete;

  setUpAll(() => registerFallbackValue(SettingsEntity.empty()));

  setUp(() {
    settings = _Settings();
    notifications = _Notifications();
    alarms = _Alarms();
    delete = _Delete();
    when(() => notifications.configureNotifications(
          any(),
          requestPermission: any(named: 'requestPermission'),
        )).thenAnswer((_) async => right(SettingsEntity.empty()));
    when(() => settings.clearAllData())
        .thenAnswer((_) async => right(null));
    when(() => alarms.cancelAll()).thenAnswer((_) async {});
  });

  SettingsBloc build() =>
      SettingsBloc(settings, notifications, alarms, delete);

  blocTest<SettingsBloc, SettingsState>(
    'a refused account deletion wipes nothing',
    setUp: () => when(() => delete()).thenAnswer(
      (_) async => left(const AuthFailure('Sign in again.')),
    ),
    build: build,
    act: (bloc) => bloc.add(ClearAllDataEvent(deleteAccount: true)),
    verify: (bloc) {
      expect(bloc.state.status, SettingsBlocStatus.failure);
      expect(bloc.state.errorMessage, 'Sign in again.');
      verifyNever(() => settings.clearAllData());
    },
  );

  blocTest<SettingsBloc, SettingsState>(
    'a deleted account also wipes the phone',
    setUp: () =>
        when(() => delete()).thenAnswer((_) async => right(null)),
    build: build,
    act: (bloc) => bloc.add(ClearAllDataEvent(deleteAccount: true)),
    verify: (bloc) {
      expect(bloc.state.status, SettingsBlocStatus.cleared);
      verify(() => settings.clearAllData()).called(1);
    },
  );
}
