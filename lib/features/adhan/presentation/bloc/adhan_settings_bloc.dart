import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor/features/adhan/domain/entities/adhan_preference.dart';
import 'package:noor/features/adhan/domain/usecases/get_all_adhan_preferences.dart';
import 'package:noor/features/adhan/domain/usecases/update_adhan_preference.dart';
import 'package:noor/features/adhan/domain/repositories/adhan_preference_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

// Events
abstract class AdhanSettingsEvent {}

class LoadAdhanSettingsEvent extends AdhanSettingsEvent {}

class UpdateAdhanSettingsEvent extends AdhanSettingsEvent {
  final AdhanPreference preference;
  UpdateAdhanSettingsEvent(this.preference);
}

class FlushPendingAdhanSettingsEvent extends AdhanSettingsEvent {
  final bool refreshSchedules;

  FlushPendingAdhanSettingsEvent({this.refreshSchedules = false});
}

class ResetAdhanSettingsEvent extends AdhanSettingsEvent {}

class PlayAudioPreviewEvent extends AdhanSettingsEvent {
  final AdhanAudioVariant variant;
  final double volume;
  PlayAudioPreviewEvent({required this.variant, required this.volume});
}

class StopAudioPreviewEvent extends AdhanSettingsEvent {}

// States
enum AdhanSettingsStatus { initial, loading, success, failure }

class AdhanSettingsState {
  final AdhanSettingsStatus status;
  final List<AdhanPreference> preferences;
  final String? errorMessage;
  final AdhanAudioVariant? previewingVariant;

  AdhanSettingsState({
    required this.status,
    required this.preferences,
    this.errorMessage,
    this.previewingVariant,
  });

  factory AdhanSettingsState.initial() {
    return AdhanSettingsState(
      status: AdhanSettingsStatus.initial,
      preferences: [],
    );
  }

  AdhanSettingsState copyWith({
    AdhanSettingsStatus? status,
    List<AdhanPreference>? preferences,
    String? errorMessage,
    AdhanAudioVariant? previewingVariant,
    bool clearPreview = false,
  }) {
    return AdhanSettingsState(
      status: status ?? this.status,
      preferences: preferences ?? this.preferences,
      errorMessage: errorMessage ?? this.errorMessage,
      previewingVariant: clearPreview
          ? null
          : (previewingVariant ?? this.previewingVariant),
    );
  }
}

@injectable
class AdhanSettingsBloc extends Bloc<AdhanSettingsEvent, AdhanSettingsState> {
  final GetAllAdhanPreferences _getAllPreferences;
  final UpdateAdhanPreference _updatePreference;
  final AdhanPreferenceRepository _repository;
  final AudioPlayer _previewPlayer = AudioPlayer();
  final Map<String, AdhanPreference> _pendingPreferenceUpdates = {};
  Timer? _preferenceFlushTimer;
  bool _isFlushingPendingPreferences = false;

  static const Duration _preferenceFlushDelay = Duration(milliseconds: 400);

  Future<void> _refreshSchedules() async {
    try {
      final settingsResult = await getIt<SettingsRepository>().getSettings();
      await settingsResult.fold((_) async {}, (settings) async {
        if (!settings.onboardingComplete) return;
        await getIt<NotificationSchedulerService>().scheduleAllReminders(
          settings,
        );
      });
    } catch (_) {
      // Preference updates should still persist even if rescheduling fails.
    }
  }

  void _queuePreferenceFlush({bool refreshSchedules = false}) {
    _preferenceFlushTimer?.cancel();
    _preferenceFlushTimer = Timer(_preferenceFlushDelay, () {
      if (!isClosed) {
        add(FlushPendingAdhanSettingsEvent(refreshSchedules: refreshSchedules));
      }
    });
  }

  Future<void> _flushPendingPreferenceUpdates(
    Emitter<AdhanSettingsState>? emit, {
    bool refreshSchedules = true,
  }) async {
    if (_isFlushingPendingPreferences || _pendingPreferenceUpdates.isEmpty) {
      return;
    }

    _isFlushingPendingPreferences = true;
    final pending = _pendingPreferenceUpdates.values.toList();
    _pendingPreferenceUpdates.clear();

    try {
      for (var i = 0; i < pending.length; i++) {
        final preference = pending[i];
        final result = await _updatePreference(preference);
        if (result.isLeft()) {
          for (var j = i; j < pending.length; j++) {
            final pendingPreference = pending[j];
            _pendingPreferenceUpdates[pendingPreference.prayerName] =
                pendingPreference;
          }
          if (emit != null) {
            emit(
              state.copyWith(
                status: AdhanSettingsStatus.failure,
                errorMessage: result.getLeft().toNullable()?.message,
              ),
            );
          }
          return;
        }
      }

      if (refreshSchedules) {
        await _refreshSchedules();
      }

      if (emit != null) {
        emit(state.copyWith(status: AdhanSettingsStatus.success));
      }
    } finally {
      _isFlushingPendingPreferences = false;
    }
  }

  AdhanSettingsBloc(
    this._getAllPreferences,
    this._updatePreference,
    this._repository,
  ) : super(AdhanSettingsState.initial()) {
    on<LoadAdhanSettingsEvent>(_onLoadSettings);
    on<UpdateAdhanSettingsEvent>(_onUpdateSettings);
    on<FlushPendingAdhanSettingsEvent>(_onFlushPendingSettings);
    on<ResetAdhanSettingsEvent>(_onResetSettings);
    on<PlayAudioPreviewEvent>(_onPlayPreview);
    on<StopAudioPreviewEvent>(_onStopPreview);
  }

  Future<void> _onLoadSettings(
    LoadAdhanSettingsEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    emit(state.copyWith(status: AdhanSettingsStatus.loading));
    final result = await _getAllPreferences();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdhanSettingsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (prefs) => emit(
        state.copyWith(status: AdhanSettingsStatus.success, preferences: prefs),
      ),
    );
  }

  Future<void> _onUpdateSettings(
    UpdateAdhanSettingsEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    final updatedList = state.preferences.map((p) {
      return p.prayerName == event.preference.prayerName ? event.preference : p;
    }).toList();

    emit(state.copyWith(preferences: updatedList));

    _pendingPreferenceUpdates[event.preference.prayerName] = event.preference;
    _queuePreferenceFlush();
  }

  Future<void> _onFlushPendingSettings(
    FlushPendingAdhanSettingsEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    await _flushPendingPreferenceUpdates(
      emit,
      refreshSchedules: event.refreshSchedules,
    );
  }

  Future<void> _onResetSettings(
    ResetAdhanSettingsEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    _preferenceFlushTimer?.cancel();
    _pendingPreferenceUpdates.clear();
    emit(state.copyWith(status: AdhanSettingsStatus.loading));
    final result = await _repository.resetAllToDefault();
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: AdhanSettingsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) async {
        final loadResult = await _getAllPreferences();
        await loadResult.fold(
          (failure) async => emit(
            state.copyWith(
              status: AdhanSettingsStatus.failure,
              errorMessage: failure.message,
            ),
          ),
          (prefs) async {
            await _refreshSchedules();
            emit(
              state.copyWith(
                status: AdhanSettingsStatus.success,
                preferences: prefs,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onPlayPreview(
    PlayAudioPreviewEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    if (event.variant == AdhanAudioVariant.silent) {
      await _previewPlayer.stop();
      emit(state.copyWith(clearPreview: true));
      return;
    }

    try {
      await _previewPlayer.stop();
      emit(state.copyWith(previewingVariant: event.variant));
      await _previewPlayer.setVolume(event.volume);
      await _previewPlayer.setAsset(event.variant.assetPath);
      await _previewPlayer.play();
    } catch (_) {
      emit(state.copyWith(clearPreview: true));
    }
  }

  Future<void> _onStopPreview(
    StopAudioPreviewEvent event,
    Emitter<AdhanSettingsState> emit,
  ) async {
    await _previewPlayer.stop();
    emit(state.copyWith(clearPreview: true));
  }

  @override
  Future<void> close() async {
    _preferenceFlushTimer?.cancel();
    await _flushPendingPreferenceUpdates(null, refreshSchedules: true);
    await _previewPlayer.dispose();
    return super.close();
  }
}
