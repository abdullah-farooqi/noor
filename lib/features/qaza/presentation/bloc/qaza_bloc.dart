import 'package:noor/core/utils/epoch_day.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/qaza/domain/entities/qaza_calendar_day.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';

enum QazaBlocStatus { initial, loading, success, failure }

enum QazaViewMode { list, calendar }

class QazaState {
  final QazaBlocStatus status;
  final QazaViewMode viewMode;
  final List<QazaItem> assignedToday;
  final List<QazaItem> completedHistory;

  /// Oldest first, capped at [QazaBloc.waitingShown].
  final List<QazaItem> waiting;
  final DateTime visibleMonth;
  final Map<int, QazaCalendarDaySummary> calendarSummaries;
  final int? selectedEpochDay;
  final List<QazaItem> selectedDayItems;
  final String? errorMessage;

  const QazaState({
    this.status = QazaBlocStatus.initial,
    this.viewMode = QazaViewMode.list,
    this.assignedToday = const [],
    this.completedHistory = const [],
    this.waiting = const [],
    required this.visibleMonth,
    this.calendarSummaries = const {},
    this.selectedEpochDay,
    this.selectedDayItems = const [],
    this.errorMessage,
  });

  factory QazaState.initial() {
    final now = DateTime.now();
    return QazaState(visibleMonth: DateTime(now.year, now.month));
  }

  QazaState copyWith({
    QazaBlocStatus? status,
    QazaViewMode? viewMode,
    List<QazaItem>? assignedToday,
    List<QazaItem>? completedHistory,
    List<QazaItem>? waiting,
    DateTime? visibleMonth,
    Map<int, QazaCalendarDaySummary>? calendarSummaries,
    int? selectedEpochDay,
    List<QazaItem>? selectedDayItems,
    bool clearSelectedDay = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return QazaState(
      status: status ?? this.status,
      viewMode: viewMode ?? this.viewMode,
      assignedToday: assignedToday ?? this.assignedToday,
      completedHistory: completedHistory ?? this.completedHistory,
      waiting: waiting ?? this.waiting,
      visibleMonth: visibleMonth ?? this.visibleMonth,
      calendarSummaries: calendarSummaries ?? this.calendarSummaries,
      selectedEpochDay: clearSelectedDay
          ? null
          : (selectedEpochDay ?? this.selectedEpochDay),
      selectedDayItems: clearSelectedDay
          ? const []
          : (selectedDayItems ?? this.selectedDayItems),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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

class ChangeQazaViewMode extends QazaEvent {
  final QazaViewMode viewMode;
  ChangeQazaViewMode(this.viewMode);
}

class ChangeQazaCalendarMonth extends QazaEvent {
  final DateTime month;
  ChangeQazaCalendarMonth(this.month);
}

class SelectQazaCalendarDay extends QazaEvent {
  final int epochDay;
  SelectQazaCalendarDay(this.epochDay);
}

@injectable
class QazaBloc extends Bloc<QazaEvent, QazaState> {
  static const int waitingShown = 30;

  final QazaRepository _qazaRepository;

  QazaBloc(this._qazaRepository) : super(QazaState.initial()) {
    on<LoadQazaQueue>(_onLoadQazaQueue);
    on<CompleteQazaItemEvent>(_onCompleteQazaItem);
    on<AddManualQazaItemEvent>(_onAddManualQazaItem);
    on<ChangeQazaViewMode>(_onChangeViewMode);
    on<ChangeQazaCalendarMonth>(_onChangeCalendarMonth);
    on<SelectQazaCalendarDay>(_onSelectCalendarDay);
  }

  ({int start, int end}) _monthEpochRange(DateTime month) {
    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);
    return (start: localEpochDay(startDate), end: localEpochDay(endDate));
  }

  Future<Map<int, QazaCalendarDaySummary>> _loadCalendarSummaries(
    DateTime month,
  ) async {
    final range = _monthEpochRange(month);
    final result = await _qazaRepository.getCalendarSummaries(
      startEpochDay: range.start,
      endEpochDay: range.end,
    );
    return result.fold((_) => {}, (summaries) {
      return {for (final summary in summaries) summary.epochDay: summary};
    });
  }

  Future<void> _onLoadQazaQueue(
    LoadQazaQueue event,
    Emitter<QazaState> emit,
  ) async {
    // Spinner only when there is nothing on screen yet.
    if (state.status != QazaBlocStatus.success) {
      emit(state.copyWith(status: QazaBlocStatus.loading));
    }

    final assignedResult = await _qazaRepository.getTodaysQaza();
    final historyResult = await _qazaRepository.getRecentCompletedHistory();
    final waiting = (await _qazaRepository.getPendingQaza(
      waitingShown,
    )).getOrElse((_) => state.waiting);
    final calendarSummaries = await _loadCalendarSummaries(state.visibleMonth);
    // Keep the open calendar day in step after a completion.
    final selectedDay = state.selectedEpochDay;
    final selectedItems = selectedDay == null
        ? null
        : (await _qazaRepository.getItemsForMissedDate(
            selectedDay,
          )).getOrElse((_) => state.selectedDayItems);

    assignedResult.fold(
      (failure) => emit(
        state.copyWith(
          status: QazaBlocStatus.failure,
          errorMessage: 'Failed to load today\'s Qaza: ${failure.toString()}',
        ),
      ),
      (assigned) {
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
                assignedToday: assigned,
                completedHistory: history,
                waiting: waiting,
                calendarSummaries: calendarSummaries,
                selectedDayItems: selectedItems,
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
    emit(state.copyWith(clearError: true));
    final result = await _qazaRepository.completeQazaItem(event.qazaItemId);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) => add(LoadQazaQueue()),
    );
  }

  Future<void> _onAddManualQazaItem(
    AddManualQazaItemEvent event,
    Emitter<QazaState> emit,
  ) async {
    final result = await _qazaRepository.addManualQazaItem(event.prayerName);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) => add(LoadQazaQueue()),
    );
  }

  Future<void> _onChangeViewMode(
    ChangeQazaViewMode event,
    Emitter<QazaState> emit,
  ) async {
    // FIX Bug 6: Clear summaries if switching to calendar to show a spinner and avoid stale flash.
    if (event.viewMode == QazaViewMode.calendar) {
      emit(state.copyWith(viewMode: event.viewMode, calendarSummaries: {}));
      final summaries = await _loadCalendarSummaries(state.visibleMonth);
      emit(state.copyWith(calendarSummaries: summaries));
    } else {
      emit(state.copyWith(viewMode: event.viewMode));
    }
  }

  Future<void> _onChangeCalendarMonth(
    ChangeQazaCalendarMonth event,
    Emitter<QazaState> emit,
  ) async {
    final month = DateTime(event.month.year, event.month.month);
    final summaries = await _loadCalendarSummaries(month);
    emit(
      state.copyWith(
        visibleMonth: month,
        calendarSummaries: summaries,
        clearSelectedDay: true,
      ),
    );
  }

  Future<void> _onSelectCalendarDay(
    SelectQazaCalendarDay event,
    Emitter<QazaState> emit,
  ) async {
    final result = await _qazaRepository.getItemsForMissedDate(event.epochDay);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (items) => emit(
        state.copyWith(
          selectedEpochDay: event.epochDay,
          selectedDayItems: items,
        ),
      ),
    );
  }
}
