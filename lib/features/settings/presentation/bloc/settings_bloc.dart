import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';

enum SettingsBlocStatus { initial, loading, success, failure }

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

class ClearAllDataEvent extends SettingsEvent {}

@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _settingsRepository;
  final NotificationSchedulerService _notificationScheduler;

  SettingsBloc(this._settingsRepository, this._notificationScheduler)
    : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<SaveSettingsEvent>(_onSaveSettings);
    on<ClearAllDataEvent>(_onClearAllData);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));
    final result = await _settingsRepository.getSettings();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Failed to load settings: ${failure.toString()}',
        ),
      ),
      (settings) => emit(
        state.copyWith(status: SettingsBlocStatus.success, settings: settings),
      ),
    );
  }

  Future<void> _onSaveSettings(
    SaveSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));

    var settingsToSave = event.settings;
    if (event.settings.notificationsEnabled) {
      final shouldRequestPermission =
          state.settings?.notificationsEnabled != true;
      final notificationResult = await _notificationScheduler
          .configureNotifications(
            event.settings,
            requestPermission: shouldRequestPermission,
          );
      final failed = notificationResult.fold(
        (failure) {
          emit(
            state.copyWith(
              status: SettingsBlocStatus.failure,
              errorMessage:
                  'Failed to configure notifications: ${failure.toString()}',
            ),
          );
          return true;
        },
        (updatedSettings) {
          settingsToSave = updatedSettings;
          return false;
        },
      );
      if (failed) return;
    } else {
      await _notificationScheduler.configureNotifications(
        event.settings,
        requestPermission: false,
      );
    }

    final result = await _settingsRepository.saveSettings(settingsToSave);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SettingsBlocStatus.failure,
          errorMessage: 'Failed to save settings: ${failure.toString()}',
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: SettingsBlocStatus.success,
          settings: settingsToSave,
        ),
      ),
    );
  }

  Future<void> _onClearAllData(
    ClearAllDataEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsBlocStatus.loading));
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
      (_) => emit(
        state.copyWith(
          status: SettingsBlocStatus.success,
          settings: null,
        ),
      ),
    );
  }
}
