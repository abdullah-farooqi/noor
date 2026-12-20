import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/dashboard/domain/services/streak.dart';
import 'dart:async' show StreamSubscription, Timer, unawaited;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/platform/battery_optimization_helper.dart';
// qamar_controller is retained here because LastPrayerAction enum is defined there.
import 'package:noor/core/widgets/qamar/qamar_controller.dart';
import 'package:noor/features/background/domain/services/app_maintenance_service.dart';
import 'package:noor/features/dashboard/domain/entities/daily_plan.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_times_entity.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState {
  final DashboardStatus status;
  final List<PrayerEntry> todayPrayers;
  final PrayerTimesEntity? todayTimes;
  final PrayerName? activePrayer;
  final PrayerName? nextPrayer;
  final Duration countdown;
  final String weeklyProgress;
  final DailyPlan? dailyPlan;
  final bool showResetBanner;
  final bool showCorrectionBanner;
  final PrayerEntry? correctionPrayer;
  final bool showBatteryBanner;
  final bool showExactAlarmBanner;
  final SettingsEntity? settings;
  final String? errorMessage;
  final LastPrayerAction lastAction;
  final bool isFreshStart;
  final bool isLongAbsence;

  /// Null until loaded, or while streaks are switched off.
  final ({int current, int best})? streak;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.todayPrayers = const [],
    this.todayTimes,
    this.activePrayer,
    this.nextPrayer,
    this.countdown = Duration.zero,
    this.weeklyProgress = '',
    this.dailyPlan,
    this.showResetBanner = false,
    this.showCorrectionBanner = false,
    this.correctionPrayer,
    this.showBatteryBanner = false,
    this.showExactAlarmBanner = false,
    this.settings,
    this.errorMessage,
    this.lastAction = LastPrayerAction.none,
    this.isFreshStart = false,
    this.isLongAbsence = false,
    this.streak,
  });

  DashboardState copyWith({
    DashboardStatus? status,
    List<PrayerEntry>? todayPrayers,
    PrayerTimesEntity? todayTimes,
    PrayerName? activePrayer,
    bool clearActivePrayer = false,
    PrayerName? nextPrayer,
    Duration? countdown,
    String? weeklyProgress,
    DailyPlan? dailyPlan,
    bool? showResetBanner,
    bool? showCorrectionBanner,
    PrayerEntry? correctionPrayer,
    bool? showBatteryBanner,
    bool? showExactAlarmBanner,
    SettingsEntity? settings,
    String? errorMessage,
    LastPrayerAction? lastAction,
    bool? isFreshStart,
    bool? isLongAbsence,
    ({int current, int best})? streak,
  }) {
    return DashboardState(
      status: status ?? this.status,
      todayPrayers: todayPrayers ?? this.todayPrayers,
      todayTimes: todayTimes ?? this.todayTimes,
      activePrayer: clearActivePrayer
          ? null
          : (activePrayer ?? this.activePrayer),
      nextPrayer: nextPrayer ?? this.nextPrayer,
      countdown: countdown ?? this.countdown,
      weeklyProgress: weeklyProgress ?? this.weeklyProgress,
      dailyPlan: dailyPlan ?? this.dailyPlan,
      showResetBanner: showResetBanner ?? this.showResetBanner,
      showCorrectionBanner: showCorrectionBanner ?? this.showCorrectionBanner,
      correctionPrayer: correctionPrayer ?? this.correctionPrayer,
      showBatteryBanner: showBatteryBanner ?? this.showBatteryBanner,
      showExactAlarmBanner: showExactAlarmBanner ?? this.showExactAlarmBanner,
      settings: settings ?? this.settings,
      errorMessage: errorMessage ?? this.errorMessage,
      lastAction: lastAction ?? this.lastAction,
      isFreshStart: isFreshStart ?? this.isFreshStart,
      isLongAbsence: isLongAbsence ?? this.isLongAbsence,
      streak: streak ?? this.streak,
    );
  }
}

abstract class DashboardEvent {}

class LoadDashboard extends DashboardEvent {}

class UpdateTodaysPrayers extends DashboardEvent {
  final List<PrayerEntry> prayers;
  UpdateTodaysPrayers(this.prayers);
}

class UpdateCountdownTick extends DashboardEvent {}

class ClearLastActionEvent extends DashboardEvent {}

class LogPrayerEvent extends DashboardEvent {
  final PrayerName prayerName;
  final PrayerStatus status;
  LogPrayerEvent({required this.prayerName, required this.status});
}

class ConfirmCorrectionEvent extends DashboardEvent {}

class RejectCorrectionEvent extends DashboardEvent {}

class DismissBatteryBannerEvent extends DashboardEvent {}

class OpenBatteryOptimizationEvent extends DashboardEvent {}

class ResetWeeklyStatsEvent extends DashboardEvent {}

class RequestExactAlarmPermissionEvent extends DashboardEvent {}

class CompleteAssignedQazaEvent extends DashboardEvent {
  final int qazaItemId;
  CompleteAssignedQazaEvent(this.qazaItemId);
}

/// A prayer window closed, or the app came back to the front.
class RefreshDashboard extends DashboardEvent {}

class DashboardMaintenanceComplete extends DashboardEvent {
  final String? errorMessage;
  DashboardMaintenanceComplete({this.errorMessage});
}

@injectable
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final PrayerRepository _prayerRepository;
  final PrayerTimesRepository _prayerTimesRepository;
  final SettingsRepository _settingsRepository;
  final AppMaintenanceService _appMaintenanceService;
  final NotificationSchedulerService _notificationScheduler;

  StreamSubscription<List<PrayerEntry>>? _prayersSubscription;
  Timer? _countdownTimer;
  Timer? _actionTimer;
  int? _loadedDay;

  /// Before Fajr the screen still shows yesterday, so last night's Isha can be
  /// logged. [_shownDay] is that day, and [_rollover] today's Fajr.
  DateTime? _shownDay;
  DateTime? _rollover;

  DashboardBloc(
    this._prayerRepository,
    this._prayerTimesRepository,
    this._settingsRepository,
    this._appMaintenanceService,
    this._notificationScheduler,
  ) : super(const DashboardState()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<UpdateTodaysPrayers>(_onUpdateTodaysPrayers);
    on<UpdateCountdownTick>(_onUpdateCountdownTick);
    on<ClearLastActionEvent>(_onClearLastAction);
    on<LogPrayerEvent>(_onLogPrayer);
    on<ConfirmCorrectionEvent>(_onConfirmCorrection);
    on<RejectCorrectionEvent>(_onRejectCorrection);
    on<DismissBatteryBannerEvent>(_onDismissBatteryBanner);
    on<OpenBatteryOptimizationEvent>(_onOpenBatteryOptimization);
    on<ResetWeeklyStatsEvent>(_onResetWeeklyStats);
    on<RequestExactAlarmPermissionEvent>(_onRequestExactAlarmPermission);
    on<CompleteAssignedQazaEvent>(_onCompleteAssignedQaza);
    on<DashboardMaintenanceComplete>(_onMaintenanceComplete);
    on<RefreshDashboard>(_onRefresh);

    // Start ticker
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(UpdateCountdownTick());
    });
  }

  @override
  Future<void> close() {
    _prayersSubscription?.cancel();
    _countdownTimer?.cancel();
    _actionTimer?.cancel();
    return super.close();
  }

  void _onClearLastAction(
    ClearLastActionEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(lastAction: LastPrayerAction.none, isFreshStart: false),
    );
  }

  void _scheduleTransientQamarState(Emitter<DashboardState> emit) {
    _actionTimer?.cancel();
    _actionTimer = Timer(const Duration(seconds: 3), () {
      if (!isClosed) add(ClearLastActionEvent());
    });
  }

  LastPrayerAction _lastActionForStatus(PrayerStatus status) {
    return switch (status) {
      PrayerStatus.prayedOnTime => LastPrayerAction.prayed,
      PrayerStatus.qaza => LastPrayerAction.qaza,
      PrayerStatus.missed => LastPrayerAction.missed,
      PrayerStatus.notLogged => LastPrayerAction.none,
    };
  }

  bool _computeLongAbsence(List<PrayerEntry> weeklyLogs) {
    final cutoff = localEpochDay(DateTime.now()) - 3;
    return !weeklyLogs.any(
      (entry) =>
          entry.date >= cutoff &&
          (entry.status == PrayerStatus.prayedOnTime ||
              entry.status == PrayerStatus.qaza),
    );
  }

  Future<void> _onMaintenanceComplete(
    DashboardMaintenanceComplete event,
    Emitter<DashboardState> emit,
  ) async {
    if (event.errorMessage != null) {
      emit(state.copyWith(errorMessage: event.errorMessage));
    }
    await _showLoggedState(emit);
  }

  Future<void> _onRefresh(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.status != DashboardStatus.success) return;
    // The notification's "Yes" writes from another isolate.
    _prayerRepository.refresh();
    // Not the full app-open run: rescheduling right as an alarm is due could
    // cancel it.
    final result = await _appMaintenanceService.runAutoMarkMaintenance();
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) {},
    );
    await _showLoggedState(emit);
  }

  /// Plan, weekly line and "did you miss it?" banner, after logs changed
  /// behind the screen's back.
  Future<void> _showLoggedState(Emitter<DashboardState> emit) async {
    await _refreshDailyPlan(emit);
    final logs = (await _prayerRepository.getWeeklySummary()).toNullable();
    if (logs == null) return;
    final missed = logs.where(
      (l) => l.status == PrayerStatus.missed && l.isMutable,
    );
    emit(
      state.copyWith(
        showCorrectionBanner: missed.isNotEmpty,
        correctionPrayer: missed.firstOrNull,
      ),
    );
    await _updateWeeklyProgress(emit);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    _loadedDay = localEpochDay(DateTime.now());
    if (state.status == DashboardStatus.initial ||
        state.status == DashboardStatus.failure) {
      emit(state.copyWith(status: DashboardStatus.loading));
    }

    unawaited(
      _appMaintenanceService.runAppOpenMaintenance().then((result) {
        if (isClosed) return;
        add(
          DashboardMaintenanceComplete(
            errorMessage: result.fold((f) => f.toString(), (_) => null),
          ),
        );
      }),
    );

    final settingsResult = await _settingsRepository.getSettings();
    await settingsResult.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: DashboardStatus.failure,
            errorMessage: 'Failed to load settings: ${failure.toString()}',
          ),
        );
      },
      (settings) async {
        // Fetch prayer times for today
        final now = DateTime.now();
        final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(
          now,
        );

        await timesResult.fold(
          (failure) async {
            emit(
              state.copyWith(
                status: DashboardStatus.failure,
                errorMessage:
                    'Failed to load prayer times: ${failure.toString()}',
              ),
            );
          },
          (todayTimes) async {
            var times = todayTimes;
            _shownDay = null;
            _rollover = null;
            final since = settings.createdAt;
            // Not on the first day of use: there is no yesterday to show.
            if (now.isBefore(todayTimes.fajr) &&
                since != null &&
                since.isBefore(DateTime(now.year, now.month, now.day))) {
              final yesterday = DateTime(now.year, now.month, now.day - 1);
              final lastNight =
                  (await _prayerTimesRepository.getPrayerTimesForDay(
                    yesterday,
                  )).toNullable();
              if (lastNight != null) {
                await _prayerRepository.ensureTodaysPrayersExist(yesterday);
                times = lastNight;
                _shownDay = yesterday;
                _rollover = todayTimes.fajr;
              }
            }
            await _prayersSubscription?.cancel();

            final dailyPlanFuture = _prayerRepository.getDailyPlan(now);
            final weeklyFuture = _prayerRepository.getWeeklySummary();
            final batteryFuture =
                BatteryOptimizationHelper.isIgnoringBatteryOptimizations();

            _prayersSubscription = _prayerRepository
                .watchTodaysPrayers(_shownDay)
                .listen((prayers) {
                  add(UpdateTodaysPrayers(prayers));
                });

            final dailyPlanResult = await dailyPlanFuture;
            DailyPlan? dailyPlan;
            dailyPlanResult.fold(
              (failure) =>
                  emit(state.copyWith(errorMessage: failure.toString())),
              (plan) => dailyPlan = plan,
            );

            PrayerEntry? correctionTarget;
            var isLongAbsence = false;
            final weeklyResult = await weeklyFuture;
            weeklyResult.fold((_) {}, (logs) {
              final mutableMissed = logs.where(
                (l) => l.status == PrayerStatus.missed && l.isMutable,
              );
              if (mutableMissed.isNotEmpty) {
                correctionTarget = mutableMissed.first;
              }
              isLongAbsence = _computeLongAbsence(logs);
            });

            final isSunday = now.weekday == DateTime.sunday;
            final showReset =
                isSunday &&
                (settings.lastGraceModeResetDate == null ||
                    settings.lastGraceModeResetDate != (localEpochDay(now)));

            final ignoringBattery = await batteryFuture;
            final showBatteryBanner =
                !settings.batteryWhitelistConfirmed && !ignoringBattery;

            emit(
              state.copyWith(
                status: DashboardStatus.success,
                todayTimes: times,
                settings: settings,
                showResetBanner: showReset,
                showCorrectionBanner: correctionTarget != null,
                correctionPrayer: correctionTarget,
                showBatteryBanner: showBatteryBanner,
                showExactAlarmBanner:
                    settings.notificationsEnabled &&
                    !settings.exactAlarmPermitted,
                dailyPlan: dailyPlan,
                isLongAbsence: isLongAbsence,
              ),
            );

            _updateActiveAndNextPrayers(emit);
            await _updateWeeklyProgress(emit);
          },
        );
      },
    );
  }

  void _onUpdateTodaysPrayers(
    UpdateTodaysPrayers event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(todayPrayers: event.prayers));
    _updateActiveAndNextPrayers(emit);
  }

  void _onUpdateCountdownTick(
    UpdateCountdownTick event,
    Emitter<DashboardState> emit,
  ) {
    if (state.todayTimes == null) return;
    final today = localEpochDay(DateTime.now());
    if (_loadedDay != null && _loadedDay != today) {
      _loadedDay = today;
      add(LoadDashboard());
      return;
    }
    final rollover = _rollover;
    if (rollover != null && !DateTime.now().isBefore(rollover)) {
      _rollover = null;
      add(LoadDashboard());
      return;
    }
    final before = state.nextPrayer;
    _updateActiveAndNextPrayers(emit);
    // A new prayer time began, so the previous window just closed.
    if (before != null && state.nextPrayer != before) add(RefreshDashboard());
  }

  Future<void> _onLogPrayer(
    LogPrayerEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result = await _prayerRepository.logPrayer(
      prayerName: event.prayerName,
      status: event.status,
      method: LogMethod.manual,
      forDay: _shownDay,
    );
    if (result.isLeft()) {
      emit(
        state.copyWith(errorMessage: result.getLeft().toNullable().toString()),
      );
      return;
    }

    if (event.status != PrayerStatus.notLogged) {
      await _notificationScheduler.cancelCheckIn(event.prayerName, _shownDay);
    }

    final action = _lastActionForStatus(event.status);
    if (action != LastPrayerAction.none) {
      emit(
        state.copyWith(
          lastAction: action,
          isLongAbsence: false,
          isFreshStart: false,
        ),
      );
      _scheduleTransientQamarState(emit);
    }

    await _showLoggedState(emit);
  }

  Future<void> _onConfirmCorrection(
    ConfirmCorrectionEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.correctionPrayer == null || state.correctionPrayer!.id == null) {
      return;
    }

    // User confirms they missed it. We set isMutable to false to finalize it.
    final result = await _prayerRepository.correctPrayer(
      state.correctionPrayer!.id!,
      PrayerStatus.missed,
    );

    await result.fold(
      (failure) async => emit(state.copyWith(errorMessage: failure.toString())),
      (_) async {
        emit(state.copyWith(showCorrectionBanner: false));
        await _refreshDailyPlan(emit);
      },
    );
  }

  Future<void> _onRejectCorrection(
    RejectCorrectionEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.correctionPrayer == null || state.correctionPrayer!.id == null) {
      return;
    }

    // User claims they did pray it. We correct it to PRAYED_ON_TIME
    final result = await _prayerRepository.correctPrayer(
      state.correctionPrayer!.id!,
      PrayerStatus.prayedOnTime,
    );

    await result.fold(
      (failure) async => emit(state.copyWith(errorMessage: failure.toString())),
      (_) async {
        emit(state.copyWith(showCorrectionBanner: false));
        await _refreshDailyPlan(emit);
      },
    );
  }

  Future<void> _onOpenBatteryOptimization(
    OpenBatteryOptimizationEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await BatteryOptimizationHelper.openBatteryOptimizationSettings();
  }

  Future<void> _onDismissBatteryBanner(
    DismissBatteryBannerEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.settings == null) return;
    final updatedSettings = state.settings!.copyWith(
      batteryWhitelistConfirmed: true,
    );
    final result = await _settingsRepository.saveSettings(updatedSettings);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (_) => emit(
        state.copyWith(showBatteryBanner: false, settings: updatedSettings),
      ),
    );
  }

  Future<void> _onRequestExactAlarmPermission(
    RequestExactAlarmPermissionEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.settings == null) return;

    final notificationResult = await _notificationScheduler
        .configureNotifications(
          state.settings!.copyWith(notificationsEnabled: true),
          requestPermission: true,
        );

    await notificationResult.fold(
      (failure) async => emit(state.copyWith(errorMessage: failure.toString())),
      (updatedSettings) async {
        final saveResult = await _settingsRepository.saveSettings(
          updatedSettings,
        );
        saveResult.fold(
          (failure) => emit(state.copyWith(errorMessage: failure.toString())),
          (_) => emit(
            state.copyWith(
              settings: updatedSettings,
              showExactAlarmBanner:
                  updatedSettings.notificationsEnabled &&
                  !updatedSettings.exactAlarmPermitted,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onResetWeeklyStats(
    ResetWeeklyStatsEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.settings == null) return;
    final todayEpoch = localEpochDay(DateTime.now());
    final updatedSettings = state.settings!.copyWith(
      lastGraceModeResetDate: todayEpoch,
    );
    final result = await _settingsRepository.saveSettings(updatedSettings);

    if (result.isLeft()) {
      emit(
        state.copyWith(errorMessage: result.getLeft().toNullable().toString()),
      );
      return;
    }
    emit(
      state.copyWith(
        showResetBanner: false,
        settings: updatedSettings,
        isFreshStart: true,
        lastAction: LastPrayerAction.reset,
      ),
    );
    _scheduleTransientQamarState(emit);
    await _updateWeeklyProgress(emit);
  }

  Future<void> _onCompleteAssignedQaza(
    CompleteAssignedQazaEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final result = await _prayerRepository.completeAssignedQaza(
      event.qazaItemId,
    );
    await result.fold(
      (failure) async => emit(state.copyWith(errorMessage: failure.toString())),
      (_) async {
        await _refreshDailyPlan(emit);
        await _updateWeeklyProgress(emit);
      },
    );
  }

  Future<void> _refreshDailyPlan(Emitter<DashboardState> emit) async {
    final result = await _prayerRepository.getDailyPlan(DateTime.now());
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.toString())),
      (plan) => emit(state.copyWith(dailyPlan: plan)),
    );
  }

  // Helper: updates active/next prayers and countdown calculation
  void _updateActiveAndNextPrayers(Emitter<DashboardState> emit) {
    final times = state.todayTimes;
    if (times == null) return;

    final now = DateTime.now();
    PrayerName? active;
    PrayerName? next;
    Duration countdown = Duration.zero;

    if (now.isBefore(times.fajr)) {
      active = null;
      next = PrayerName.fajr;
      countdown = times.fajr.difference(now);
    } else if (now.isBefore(times.dhuhr)) {
      active = PrayerName.fajr;
      next = PrayerName.dhuhr;
      countdown = times.dhuhr.difference(now);
    } else if (now.isBefore(times.asr)) {
      active = PrayerName.dhuhr;
      next = PrayerName.asr;
      countdown = times.asr.difference(now);
    } else if (now.isBefore(times.maghrib)) {
      active = PrayerName.asr;
      next = PrayerName.maghrib;
      countdown = times.maghrib.difference(now);
    } else if (now.isBefore(times.isha)) {
      active = PrayerName.maghrib;
      next = PrayerName.isha;
      countdown = times.isha.difference(now);
    } else {
      active = PrayerName.isha;
      next = PrayerName.fajr;
      // Fajr of tomorrow (estimate +24h to avoid API fetch latency for tomorrow)
      final tomorrowFajr = times.fajr.add(const Duration(days: 1));
      countdown = tomorrowFajr.difference(now);
    }

    emit(
      state.copyWith(
        activePrayer: active,
        clearActivePrayer: active == null,
        nextPrayer: next,
        countdown: countdown,
      ),
    );
  }

  // Helper: updates weekly progress string
  Future<void> _updateStreak(Emitter<DashboardState> emit) async {
    if (!(state.settings?.streaksVisible ?? false)) return;
    final result = await _prayerRepository.getPrayedDays();
    if (emit.isDone) return;
    // A failed read just leaves the last shown streak.
    result.fold((_) {}, (days) {
      emit(
        state.copyWith(
          streak: computeStreak(days, localEpochDay(DateTime.now())),
        ),
      );
    });
  }

  Future<void> _updateWeeklyProgress(Emitter<DashboardState> emit) async {
    await _updateStreak(emit);
    final now = DateTime.now();

    // Find Monday of the current week (weekday: 1 = Monday)
    final daysToSubtract = now.weekday - 1;
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: daysToSubtract));
    final mondayEpoch = localEpochDay(monday);

    // Filter lower-bound by max(monday, lastGraceModeResetDate)
    int filterEpoch = mondayEpoch;
    if (state.settings?.lastGraceModeResetDate != null) {
      if (state.settings!.lastGraceModeResetDate! > filterEpoch) {
        filterEpoch = state.settings!.lastGraceModeResetDate!;
      }
    }

    final weeklyResult = await _prayerRepository.getWeeklySummary();
    if (emit.isDone) return;
    weeklyResult.fold(
      (_) {
        if (emit.isDone) return;
        emit(
          state.copyWith(weeklyProgress: 'Keep going. Every prayer counts.'),
        );
      },
      (logs) {
        if (emit.isDone) return;
        // Count distinct days since filterEpoch where status is prayedOnTime or qaza
        final activeLogs = logs.where(
          (l) =>
              l.date >= filterEpoch &&
              (l.status == PrayerStatus.prayedOnTime ||
                  l.status == PrayerStatus.qaza),
        );

        final distinctDays = activeLogs.map((l) => l.date).toSet().length;

        String msg;
        if (state.settings?.lastGraceModeResetDate != null &&
            state.settings!.lastGraceModeResetDate! >= mondayEpoch) {
          // Grace reset was triggered this week
          msg = distinctDays == 0
              ? 'Fresh start. One prayer at a time.'
              : 'You prayed $distinctDays day(s) since reset. Great start.';
        } else {
          msg = 'You prayed $distinctDays/7 days this week. Keep going.';
        }

        if (!emit.isDone) {
          emit(state.copyWith(weeklyProgress: msg));
        }
      },
    );
  }
}
