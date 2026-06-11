import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';

enum QazaBlocStatus { initial, loading, success, failure }

class QazaState {
  final QazaBlocStatus status;
  final List<QazaItem> pendingItems;
  final List<QazaItem> completedHistory;
  final String? errorMessage;

  const QazaState({
    this.status = QazaBlocStatus.initial,
    this.pendingItems = const [],
    this.completedHistory = const [],
    this.errorMessage,
  });

  QazaState copyWith({
    QazaBlocStatus? status,
    List<QazaItem>? pendingItems,
    List<QazaItem>? completedHistory,
    String? errorMessage,
  }) {
    return QazaState(
      status: status ?? this.status,
      pendingItems: pendingItems ?? this.pendingItems,
      completedHistory: completedHistory ?? this.completedHistory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

abstract class QazaEvent {}

class LoadQazaQueue extends QazaEvent {}

class CompleteQazaItemEvent extends QazaEvent {
  final int qazaItemId;
  CompleteQazaItemEvent(this.qazaItemId);
}

class AddManualQazaItemEvent extends QazaEvent {
  final PrayerName prayerName;
  AddManualQazaItemEvent(this.prayerName);
}

@injectable
class QazaBloc extends Bloc<QazaEvent, QazaState> {
  final QazaRepository _qazaRepository;

  QazaBloc(this._qazaRepository) : super(const QazaState()) {
    on<LoadQazaQueue>(_onLoadQazaQueue);
    on<CompleteQazaItemEvent>(_onCompleteQazaItem);
    on<AddManualQazaItemEvent>(_onAddManualQazaItem);
  }

  Future<void> _onLoadQazaQueue(
    LoadQazaQueue event,
    Emitter<QazaState> emit,
  ) async {
    emit(state.copyWith(status: QazaBlocStatus.loading));

    final pendingResult = await _qazaRepository.getPendingQaza(100);
    final historyResult = await _qazaRepository.getQazaHistory(20);

    pendingResult.fold(
      (failure) => emit(
        state.copyWith(
          status: QazaBlocStatus.failure,
          errorMessage: 'Failed to load Qaza items: ${failure.toString()}',
        ),
      ),
      (pending) {
        historyResult.fold(
          (failure) => emit(
            state.copyWith(
              status: QazaBlocStatus.failure,
              errorMessage:
                  'Failed to load Qaza history: ${failure.toString()}',
            ),
          ),
          (history) {
            emit(
              state.copyWith(
                status: QazaBlocStatus.success,
                pendingItems: pending,
                completedHistory: history,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onCompleteQazaItem(
    CompleteQazaItemEvent event,
    Emitter<QazaState> emit,
  ) async {
    final result = await _qazaRepository.completeQazaItem(event.qazaItemId);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) {
        // Reload queue to reflect updates
        add(LoadQazaQueue());
      },
    );
  }

  Future<void> _onAddManualQazaItem(
    AddManualQazaItemEvent event,
    Emitter<QazaState> emit,
  ) async {
    final todayEpoch =
        DateTime.now().toLocal().millisecondsSinceEpoch ~/ 86400000;
    final result = await _qazaRepository.addQazaItem(
      event.prayerName,
      todayEpoch,
    );
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) {
        // Reload queue to reflect updates
        add(LoadQazaQueue());
      },
    );
  }
}
