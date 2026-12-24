import 'package:noor/core/constants/prayer_constants.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/prayer_gate/domain/entities/gate_state.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_service.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_sticky_notification_service.dart';
import 'package:noor/features/prayer_gate/domain/utils/blocked_apps_codec.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

enum PrayerGateStatus { initial, inactive, active, bypassed, logged }

class PrayerGateState {
  final PrayerGateStatus status;
  final GateState gateState;
  final String? loggedStatus;
  final String? errorMessage;
  final bool attendsJumuah;

  const PrayerGateState({
    this.status = PrayerGateStatus.initial,
    this.gateState = const GateState.inactive(),
    this.loggedStatus,
    this.errorMessage,
    this.attendsJumuah = true,
  });

  bool get isGateActive =>
      status == PrayerGateStatus.active && gateState.isActive;

  PrayerGateState copyWith({
    PrayerGateStatus? status,
    GateState? gateState,
    String? loggedStatus,
    String? errorMessage,
    bool? attendsJumuah,
    bool clearError = false,
  }) {
    return PrayerGateState(
      status: status ?? this.status,
      gateState: gateState ?? this.gateState,
      loggedStatus: loggedStatus ?? this.loggedStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      attendsJumuah: attendsJumuah ?? this.attendsJumuah,
    );
  }
}

abstract class PrayerGateEvent {}

class PrayerGateStarted extends PrayerGateEvent {}

class PrayerGatePrayedTapped extends PrayerGateEvent {}

class PrayerGateQazaTapped extends PrayerGateEvent {}

class PrayerGateMissedTapped extends PrayerGateEvent {}

class PrayerGateGraceBypassTapped extends PrayerGateEvent {}

class PrayerGateResetNavigation extends PrayerGateEvent {}

class _GateChanged extends PrayerGateEvent {
  final GateState gateState;
  _GateChanged(this.gateState);
}

class PrayerGateSystemOverlayAction extends PrayerGateEvent {
  final OverlayAction action;
  PrayerGateSystemOverlayAction(this.action);
}

@lazySingleton
class PrayerGateBloc extends Bloc<PrayerGateEvent, PrayerGateState> {
  final PrayerGateService _gateService;
  final PrayerRepository _prayerRepository;
  final SettingsRepository _settingsRepository;
  final PrayerGatePlatform _platform;
  final PrayerGateStickyNotificationService _stickyNotifications;
  StreamSubscription<GateState>? _gateSubscription;
  StreamSubscription<OverlayAction>? _overlaySubscription;
  StreamSubscription<SettingsEntity>? _settingsSubscription;

  PrayerGateBloc(
    this._gateService,
    this._prayerRepository,
    this._settingsRepository,
    this._platform,
    this._stickyNotifications,
  ) : super(const PrayerGateState()) {
    on<PrayerGateStarted>(_onStarted);
    on<PrayerGatePrayedTapped>(_onPrayed);
    on<PrayerGateQazaTapped>(_onQaza);
    on<PrayerGateMissedTapped>(_onMissed);
    on<PrayerGateGraceBypassTapped>(_onGraceBypass);
    on<PrayerGateResetNavigation>(_onResetNavigation);
    on<PrayerGateSystemOverlayAction>(_onSystemOverlayAction);
    on<_GateChanged>(_onGateChanged);
  }

  bool _attendsJumuah = true;

  Future<void> _onStarted(
    PrayerGateStarted event,
    Emitter<PrayerGateState> emit,
  ) async {
    await _gateSubscription?.cancel();
    await _overlaySubscription?.cancel();
    await _settingsSubscription?.cancel();

    _overlaySubscription = _platform.watchOverlayActions().listen((action) {
      if (!isClosed) add(PrayerGateSystemOverlayAction(action));
    });

    _settingsSubscription = _settingsRepository.watchSettings().listen((
      settings,
    ) async {
      if (isClosed) return;
      _attendsJumuah = settings.jumuahEnabled;
      if (state.gateState.isActive) {
        await _syncTier3Monitoring(state.gateState);
      }
    });

    _gateSubscription = _gateService.watchGateState().listen((gateState) {
      if (!isClosed) add(_GateChanged(gateState));
    });
  }

  Future<void> _onGateChanged(
    _GateChanged event,
    Emitter<PrayerGateState> emit,
  ) async {
    final gateState = event.gateState;
    emit(
      state.copyWith(
        status: gateState.isActive
            ? PrayerGateStatus.active
            : PrayerGateStatus.inactive,
        gateState: gateState,
        attendsJumuah: _attendsJumuah,
      ),
    );

    await _syncTier3Monitoring(gateState);
    await _syncTier2StickyReminder(gateState);
  }

  Future<void> _syncTier2StickyReminder(GateState gateState) async {
    await _stickyNotifications.sync(
      gateState,
      attendsJumuah: state.attendsJumuah,
    );
  }

  Future<void> _syncTier3Monitoring(GateState gateState) async {
    if (!gateState.isActive || gateState.prayerName == null) {
      await _platform.stopMonitoring();
      return;
    }

    final settingsResult = await _settingsRepository.getSettings();
    await settingsResult.fold((_) async {}, (settings) async {
      if (!settings.systemOverlayEnabled) {
        await _platform.stopMonitoring();
        return;
      }

      final overlayAllowed = await _platform.checkOverlayPermission();
      final usageAllowed = await _platform.checkUsageStatsPermission();
      if (!overlayAllowed || !usageAllowed) {
        await _platform.stopMonitoring();
        return;
      }

      final blocked = parseBlockedAppPackages(settings.blockedAppPackagesJson);
      if (blocked.isEmpty) {
        await _platform.stopMonitoring();
        return;
      }

      await _platform.startMonitoring(
        blockedPackages: blocked,
        prayerName: gateState.prayerName!.dbValue,
        graceBypassAvailable: gateState.graceBypassAvailable,
      );
    });
  }

  Future<void> _onSystemOverlayAction(
    PrayerGateSystemOverlayAction event,
    Emitter<PrayerGateState> emit,
  ) async {
    final prayer = event.action.prayer;
    switch (event.action.type) {
      case OverlayActionType.prayed:
        await _logFromGate(PrayerStatus.prayedOnTime, emit, prayer);
      case OverlayActionType.qaza:
        await _logFromGate(PrayerStatus.qaza, emit, prayer);
      case OverlayActionType.missed:
        await _logFromGate(PrayerStatus.missed, emit, prayer);
      case OverlayActionType.dismiss:
        await _bypass(emit);
    }
  }

  Future<void> _onPrayed(
    PrayerGatePrayedTapped event,
    Emitter<PrayerGateState> emit,
  ) => _logFromGate(PrayerStatus.prayedOnTime, emit);

  Future<void> _onQaza(
    PrayerGateQazaTapped event,
    Emitter<PrayerGateState> emit,
  ) => _logFromGate(PrayerStatus.qaza, emit);

  Future<void> _onMissed(
    PrayerGateMissedTapped event,
    Emitter<PrayerGateState> emit,
  ) => _logFromGate(PrayerStatus.missed, emit);

  /// [fromOverlay] names the prayer the native overlay showed, which is known
  /// even when a cold start has not computed the gate state yet.
  Future<void> _logFromGate(
    PrayerStatus status,
    Emitter<PrayerGateState> emit, [
    PrayerName? fromOverlay,
  ]) async {
    final prayer = fromOverlay ?? state.gateState.prayerName;
    if (prayer == null) return;

    final now = DateTime.now();
    final windowStart = prayer == state.gateState.prayerName
        ? state.gateState.windowStart
        : null;
    // Isha confirmed after midnight belongs to the day before.
    final forDay =
        windowStart ??
        (prayer == PrayerName.isha && now.hour < 12
            ? now.subtract(const Duration(days: 1))
            : now);

    emit(state.copyWith(clearError: true));
    final result = await _prayerRepository.logPrayer(
      prayerName: prayer,
      status: status,
      method: LogMethod.manual,
      forDay: forDay,
    );

    await result.fold(
      // Stay on the gate so the buttons remain usable.
      (failure) async => emit(state.copyWith(errorMessage: failure.toString())),
      (_) async {
        await _platform.stopMonitoring();
        await _stickyNotifications.cancel();
        await _stickyNotifications.dismissCheckIn(forDay, prayer);
        emit(
          state.copyWith(
            status: PrayerGateStatus.logged,
            loggedStatus: status.name,
            gateState: const GateState.inactive(),
          ),
        );
      },
    );
  }

  Future<void> _onGraceBypass(
    PrayerGateGraceBypassTapped event,
    Emitter<PrayerGateState> emit,
  ) => _bypass(emit);

  Future<void> _bypass(Emitter<PrayerGateState> emit) async {
    // A cold start delivers the overlay button before the first computation.
    final gate = state.gateState.prayerName == null
        ? await _gateService.computeGateState()
        : state.gateState;
    final prayer = gate.prayerName;
    final windowStart = gate.windowStart;
    if (prayer == null || windowStart == null || !gate.graceBypassAvailable) {
      return;
    }

    await _gateService.recordGraceBypass(prayer, windowStart);
    await _platform.stopMonitoring();
    await _stickyNotifications.cancel();
    emit(
      state.copyWith(
        status: PrayerGateStatus.bypassed,
        gateState: gate.copyWith(graceBypassUsed: true),
      ),
    );
  }

  void _onResetNavigation(
    PrayerGateResetNavigation event,
    Emitter<PrayerGateState> emit,
  ) {
    if (state.status == PrayerGateStatus.logged ||
        state.status == PrayerGateStatus.bypassed) {
      emit(
        state.copyWith(status: PrayerGateStatus.inactive, loggedStatus: null),
      );
    }
  }

  @override
  Future<void> close() async {
    await _gateSubscription?.cancel();
    await _overlaySubscription?.cancel();
    await _settingsSubscription?.cancel();
    // Only stop the native service/notification when the gate is not active.
    // If a window is still open, the native PRAYER_GATE_STOP AlarmManager alarm
    // will handle teardown at the correct wall-clock time.
    if (!state.isGateActive) {
      await _platform.stopMonitoring();
      await _stickyNotifications.cancel();
    }
    return super.close();
  }
}
