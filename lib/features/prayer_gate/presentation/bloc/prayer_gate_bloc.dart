import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/prayer_gate/domain/entities/gate_state.dart';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_service.dart';

enum PrayerGateStatus { initial, inactive, active, bypassed, logged, error }

class PrayerGateState {
  final PrayerGateStatus status;
  final GateState gateState;
  final String? loggedStatus;
  final String? errorMessage;

  const PrayerGateState({
    this.status = PrayerGateStatus.initial,
    this.gateState = const GateState.inactive(),
    this.loggedStatus,
    this.errorMessage,
  });

  bool get isGateActive => status == PrayerGateStatus.active && gateState.isActive;

  PrayerGateState copyWith({
    PrayerGateStatus? status,
    GateState? gateState,
    String? loggedStatus,
    String? errorMessage,
  }) {
    return PrayerGateState(
      status: status ?? this.status,
      gateState: gateState ?? this.gateState,
      loggedStatus: loggedStatus ?? this.loggedStatus,
      errorMessage: errorMessage ?? this.errorMessage,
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

@lazySingleton
class PrayerGateBloc extends Bloc<PrayerGateEvent, PrayerGateState> {
  final PrayerGateService _gateService;
  final PrayerRepository _prayerRepository;
  StreamSubscription<GateState>? _gateSubscription;

  PrayerGateBloc(this._gateService, this._prayerRepository)
      : super(const PrayerGateState()) {
    on<PrayerGateStarted>(_onStarted);
    on<PrayerGatePrayedTapped>(_onPrayed);
    on<PrayerGateQazaTapped>(_onQaza);
    on<PrayerGateMissedTapped>(_onMissed);
    on<PrayerGateGraceBypassTapped>(_onGraceBypass);
    on<PrayerGateResetNavigation>(_onResetNavigation);
  }

  Future<void> _onStarted(
    PrayerGateStarted event,
    Emitter<PrayerGateState> emit,
  ) async {
    await _gateSubscription?.cancel();
    _gateSubscription = _gateService.watchGateState().listen((gateState) {
      if (isClosed) return;
      if (state.status == PrayerGateStatus.bypassed &&
          gateState.isActive &&
          state.gateState.prayerName == gateState.prayerName) {
        return;
      }
      emit(
        state.copyWith(
          status: gateState.isActive
              ? PrayerGateStatus.active
              : PrayerGateStatus.inactive,
          gateState: gateState,
          errorMessage: null,
        ),
      );
    });
  }

  Future<void> _onPrayed(
    PrayerGatePrayedTapped event,
    Emitter<PrayerGateState> emit,
  ) async {
    await _logFromGate(PrayerStatus.prayedOnTime, emit);
  }

  Future<void> _onQaza(
    PrayerGateQazaTapped event,
    Emitter<PrayerGateState> emit,
  ) async {
    await _logFromGate(PrayerStatus.qaza, emit);
  }

  Future<void> _onMissed(
    PrayerGateMissedTapped event,
    Emitter<PrayerGateState> emit,
  ) async {
    await _logFromGate(PrayerStatus.missed, emit);
  }

  Future<void> _logFromGate(
    PrayerStatus status,
    Emitter<PrayerGateState> emit,
  ) async {
    final prayer = state.gateState.prayerName;
    if (prayer == null) return;

    final result = await _prayerRepository.logPrayer(
      prayerName: prayer,
      status: status,
      method: LogMethod.manual,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PrayerGateStatus.error,
          errorMessage: failure.toString(),
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: PrayerGateStatus.logged,
          loggedStatus: status.name,
          gateState: const GateState.inactive(),
        ),
      ),
    );
  }

  Future<void> _onGraceBypass(
    PrayerGateGraceBypassTapped event,
    Emitter<PrayerGateState> emit,
  ) async {
    final prayer = state.gateState.prayerName;
    if (prayer == null || !state.gateState.graceBypassAvailable) return;

    await _gateService.recordGraceBypass(prayer);
    emit(
      state.copyWith(
        status: PrayerGateStatus.bypassed,
        gateState: state.gateState.copyWith(graceBypassUsed: true),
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
        state.copyWith(
          status: PrayerGateStatus.inactive,
          loggedStatus: null,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _gateSubscription?.cancel();
    return super.close();
  }
}
