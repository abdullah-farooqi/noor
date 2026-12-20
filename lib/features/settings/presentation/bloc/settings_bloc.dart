import 'package:noor/features/auth/domain/use_cases/delete_account.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

enum SettingsBlocStatus { initial, loading, success, failure, cleared }

class SettingsState {
  final SettingsBlocStatus status;
  final SettingsEntity? settings;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsBlocStatus.initial,
    this.settings,
    this.errorMessage,
  });

  SettingsState copyWith({
    SettingsBlocStatus? status,
    SettingsEntity? settings,
    String? errorMessage,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

abstract class SettingsEvent {}

class LoadSettings extends SettingsEvent {}

class SaveSettingsEvent extends SettingsEvent {
  final SettingsEntity settings;
  SaveSettingsEvent(this.settings);
}

/// Saved without rescheduling: ticks change no reminder.
class SaveFridaySunnahs extends SettingsEvent {
  final String done;
  SaveFridaySunnahs(this.done);
}

class ClearAllDataEvent extends SettingsEvent {
  final bool deleteAccount;
  ClearAllDataEvent({this.deleteAccount = false});
}

@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _settingsRepository;
  final NotificationSchedulerService _notificationScheduler;
  final PrayerGateAlarmScheduler _prayerGateAlarmScheduler;
  final DeleteAccount _deleteAccount;

  SettingsBloc(
    this._settingsRepository,
    this._notificationScheduler,
    this._prayerGateAlarmScheduler,
    this._deleteAccount,
  ) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<SaveSettingsEvent>(_onSaveSettings);
    on<ClearAllDataEvent>(_onClearAllData);
    on<SaveFridaySunnahs>(_onSaveFridaySunnahs);
  }

  Future<void> _onSaveFridaySunnahs(
    SaveFridaySunnahs event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = state.settings;
    if (settings == null) return;
    // The settings stream then updates the screen.
    final result = await _settingsRepository.saveSettings(
      settings.copyWith(jumuahDone: event.done),
    );
    result.mapLeft(
      (failure) => emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Could not save: $failure',
        ),
      ),
    );
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));

    await emit.forEach<SettingsEntity>(
      _settingsRepository.watchSettings(),
      onData: (settings) => state.copyWith(
        status: SettingsBlocStatus.success,
        settings: settings,
      ),
      onError: (error, stackTrace) => state.copyWith(
        status: SettingsBlocStatus.failure,
        errorMessage: 'Failed to watch settings: $error',
      ),
    );
  }

  Future<void> _onSaveSettings(
    SaveSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));

    // Ask for permission only when notifications are being switched on.
    final shouldRequestPermission =
        event.settings.notificationsEnabled &&
        state.settings?.notificationsEnabled != true;

    // The scheduler reads prayer times using the stored settings, so save first.
    final result = await _settingsRepository.saveSettings(event.settings);
    final saveFailure = result.getLeft().toNullable();
    if (saveFailure != null) {
      emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Failed to save settings: $saveFailure',
        ),
      );
      return;
    }

    var saved = event.settings;
    final notificationResult = await _notificationScheduler
        .configureNotifications(
          event.settings,
          requestPermission: shouldRequestPermission,
        );
    await notificationResult.fold(
      (failure) async => emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Failed to configure notifications: $failure',
        ),
      ),
      (updated) async {
        if (!event.settings.notificationsEnabled) return;
        // Permission results come back on the settings object.
        saved = updated;
        await _settingsRepository.saveSettings(updated);
      },
    );

    // Sync native gate alarms now rather than at the next heartbeat.
    unawaited(_prayerGateAlarmScheduler.scheduleUpcomingWindows());
    if (shouldRequestPermission && !saved.notificationsEnabled) {
      emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage:
              'Android is blocking notifications. Allow them for Nūr in your phone settings.',
          settings: saved,
        ),
      );
      return;
    }
    emit(state.copyWith(status: SettingsBlocStatus.success, settings: saved));
  }

  Future<void> _onClearAllData(
    ClearAllDataEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));
    // Account first: if Firebase refuses, the phone's data must survive.
    if (event.deleteAccount) {
      final failure = (await _deleteAccount()).getLeft().toNullable();
      if (failure != null) {
        emit(
          state.copyWith(
            status: SettingsBlocStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }
    }
    await _notificationScheduler.configureNotifications(
      SettingsEntity.empty().copyWith(notificationsEnabled: false),
      requestPermission: false,
    );
    final result = await _settingsRepository.clearAllData();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Failed to clear data: ${failure.toString()}',
        ),
      ),
      (_) {
        unawaited(_prayerGateAlarmScheduler.cancelAll());
        emit(
          state.copyWith(
            status: SettingsBlocStatus.cleared,
            settings: SettingsEntity.empty(),
          ),
        );
      },
    );
  }
}
