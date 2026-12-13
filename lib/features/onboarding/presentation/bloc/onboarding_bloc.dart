import 'package:noor/core/utils/epoch_day.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/background/domain/services/background_task_service.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_repository.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';
import 'package:noor/features/auth/data/datasources/firebase_auth_datasource.dart';

enum OnboardingAwayDuration { skip, fewWeeks, fewMonths, yearOrMore }

enum OnboardingStatus { initial, loading, success, failure }

class OnboardingState {
  final String displayName;
  final String city;
  final String country;
  final int calculationMethod;
  final bool manualLocation;
  final String madhab;
  final bool graceModeEnabled;
  final bool hasExistingQaza;
  final int dailyQazaGoal;
  final bool enableQazaReminders;
  final bool notificationsEnabled;
  final bool prayerGateEnabled;
  final bool systemOverlayEnabled;

  final OnboardingAwayDuration awayDuration;
  final PrayerName? startingPrayer;
  final int currentPageIndex;
  final OnboardingStatus status;
  final String? errorMessage;

  const OnboardingState({
    this.displayName = '',
    this.city = '',
    this.country = '',
    this.calculationMethod = 1,
    this.manualLocation = false,
    this.madhab = 'HANAFI',
    this.graceModeEnabled = true,
    this.hasExistingQaza = false,
    this.dailyQazaGoal = 1,
    this.enableQazaReminders = true,
    this.notificationsEnabled = true,
    this.prayerGateEnabled = false,
    this.systemOverlayEnabled = false,
    this.awayDuration = OnboardingAwayDuration.skip,
    this.startingPrayer,
    this.currentPageIndex = 0,
    this.status = OnboardingStatus.initial,
    this.errorMessage,
  });

  OnboardingState copyWith({
    String? displayName,
    String? city,
    String? country,
    int? calculationMethod,
    bool? manualLocation,
    String? madhab,
    bool? graceModeEnabled,
    bool? hasExistingQaza,
    int? dailyQazaGoal,
    bool? enableQazaReminders,
    bool? notificationsEnabled,
    bool? prayerGateEnabled,
    bool? systemOverlayEnabled,
    OnboardingAwayDuration? awayDuration,
    PrayerName? startingPrayer,
    bool clearStartingPrayer = false,
    int? currentPageIndex,
    OnboardingStatus? status,
    String? errorMessage,
  }) {
    return OnboardingState(
      displayName: displayName ?? this.displayName,
      city: city ?? this.city,
      country: country ?? this.country,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      manualLocation: manualLocation ?? this.manualLocation,
      madhab: madhab ?? this.madhab,
      graceModeEnabled: graceModeEnabled ?? this.graceModeEnabled,
      hasExistingQaza: hasExistingQaza ?? this.hasExistingQaza,
      dailyQazaGoal: dailyQazaGoal ?? this.dailyQazaGoal,
      enableQazaReminders: enableQazaReminders ?? this.enableQazaReminders,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      prayerGateEnabled: prayerGateEnabled ?? this.prayerGateEnabled,
      systemOverlayEnabled: systemOverlayEnabled ?? this.systemOverlayEnabled,
      awayDuration: awayDuration ?? this.awayDuration,
      startingPrayer: clearStartingPrayer
          ? null
          : (startingPrayer ?? this.startingPrayer),
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

abstract class OnboardingEvent {}

class OnboardingNextPage extends OnboardingEvent {}

class OnboardingPreviousPage extends OnboardingEvent {}

class OnboardingUpdateQ1Name extends OnboardingEvent {
  final String displayName;
  OnboardingUpdateQ1Name(this.displayName);
}

class OnboardingUpdateQ2Location extends OnboardingEvent {
  final String city;
  final String country;
  final int calculationMethod;
  final bool manualLocation;
  OnboardingUpdateQ2Location({
    required this.city,
    required this.country,
    required this.calculationMethod,
    this.manualLocation = false,
  });
}

class OnboardingUpdateQ3PrayerStyle extends OnboardingEvent {
  final String madhab;
  final bool graceModeEnabled;
  OnboardingUpdateQ3PrayerStyle({
    required this.madhab,
    required this.graceModeEnabled,
  });
}

class OnboardingUpdateQ4QazaGoal extends OnboardingEvent {
  final bool hasExistingQaza;
  final int dailyQazaGoal;
  final OnboardingAwayDuration awayDuration;
  OnboardingUpdateQ4QazaGoal({
    required this.hasExistingQaza,
    required this.dailyQazaGoal,
    required this.awayDuration,
  });
}

class OnboardingUpdateQ5Notifications extends OnboardingEvent {
  final bool enableQazaReminders;
  final bool notificationsEnabled;
  final bool prayerGateEnabled;
  final bool systemOverlayEnabled;
  OnboardingUpdateQ5Notifications({
    required this.enableQazaReminders,
    required this.notificationsEnabled,
    required this.prayerGateEnabled,
    this.systemOverlayEnabled = false,
  });
}

class OnboardingSubmit extends OnboardingEvent {}

@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final SettingsRepository _settingsRepository;
  final QazaRepository _qazaRepository;
  final PrayerRepository _prayerRepository;
  final PrayerTimesRepository _prayerTimesRepository;
  final NotificationSchedulerService _notificationScheduler;
  final BackgroundTaskService _backgroundTaskService;
  final FirebaseAuthDatasource _authDatasource;

  bool _submitInProgress = false;

  OnboardingBloc(
    this._settingsRepository,
    this._qazaRepository,
    this._prayerRepository,
    this._prayerTimesRepository,
    this._notificationScheduler,
    this._backgroundTaskService,
    this._authDatasource,
  ) : super(const OnboardingState()) {
    on<OnboardingNextPage>((event, emit) {
      emit(state.copyWith(currentPageIndex: state.currentPageIndex + 1));
    });

    on<OnboardingPreviousPage>((event, emit) {
      if (state.currentPageIndex > 0) {
        emit(state.copyWith(currentPageIndex: state.currentPageIndex - 1));
      }
    });

    on<OnboardingUpdateQ1Name>((event, emit) {
      emit(state.copyWith(displayName: event.displayName));
    });

    on<OnboardingUpdateQ2Location>((event, emit) {
      emit(
        state.copyWith(
          city: event.city,
          country: event.country,
          calculationMethod: event.calculationMethod,
          manualLocation: event.manualLocation,
        ),
      );
    });

    on<OnboardingUpdateQ3PrayerStyle>((event, emit) {
      emit(
        state.copyWith(
          madhab: event.madhab,
          graceModeEnabled: event.graceModeEnabled,
        ),
      );
    });

    on<OnboardingUpdateQ4QazaGoal>((event, emit) {
      emit(
        state.copyWith(
          hasExistingQaza: event.hasExistingQaza,
          dailyQazaGoal: event.dailyQazaGoal,
          awayDuration: event.awayDuration,
        ),
      );
    });

    on<OnboardingUpdateQ5Notifications>((event, emit) {
      emit(
        state.copyWith(
          enableQazaReminders: event.enableQazaReminders,
          notificationsEnabled: event.notificationsEnabled,
          prayerGateEnabled: event.prayerGateEnabled,
          systemOverlayEnabled: event.systemOverlayEnabled,
        ),
      );
    });

    on<OnboardingSubmit>((event, emit) async {
      if (_submitInProgress || state.status == OnboardingStatus.loading) {
        return;
      }
      _submitInProgress = true;

      try {
        emit(state.copyWith(status: OnboardingStatus.loading));

        final fbUser = _authDatasource.currentUser;

        var settings = SettingsEntity(
          name: state.displayName.trim().isEmpty
              ? null
              : state.displayName.trim(),
          city: state.city.trim(),
          country: state.country.trim().isEmpty ? null : state.country.trim(),
          calculationMethod: state.calculationMethod,
          locationManualOverride: state.manualLocation,
          madhab: state.madhab,
          dailyQazaGoal: state.dailyQazaGoal,
          notificationsEnabled: state.notificationsEnabled,
          onboardingComplete: false,
          displayName: state.displayName.trim().isEmpty
              ? null
              : state.displayName.trim(),
          firebaseUid: fbUser?.uid,
          email: fbUser?.email,
          isGuest: fbUser == null,
          hasExistingQaza: state.hasExistingQaza,
          enableQazaReminders: state.enableQazaReminders,
          prayerGateEnabled: state.prayerGateEnabled,
          systemOverlayEnabled: state.systemOverlayEnabled,
          graceModeEnabled: state.graceModeEnabled,
          createdAt: DateTime.now(),
        );

        // Bug 1.10: Use transactional draft save that doesn't clear the
        // prayer_times cache and enforces onboardingComplete: false.
        final saveDraftResult = await _settingsRepository.saveOnboardingSetup(
          settings,
        );
        if (saveDraftResult.isLeft()) {
          emit(
            state.copyWith(
              status: OnboardingStatus.failure,
              // Back to the last question so the button works again.
              currentPageIndex: 4,
              errorMessage:
                  'Failed to save settings: ${saveDraftResult.getLeft().toNullable()}',
            ),
          );
          return;
        }

        final daysToSeed = _daysToSeedForAwayDuration(state.awayDuration);
        if (daysToSeed > 0) {
          final now = DateTime.now();
          final todayEpoch = localEpochDay(now);
          final seedItems = <({PrayerName prayerName, int missedDate})>[];

          for (var dayOffset = daysToSeed; dayOffset >= 1; dayOffset--) {
            final targetDay = todayEpoch - dayOffset;
            for (final prayer in kDailyPrayers) {
              seedItems.add((prayerName: prayer, missedDate: targetDay));
            }
          }

          final seedResult = await _qazaRepository.addQazaItemsBatch(seedItems);
          final seedFailure = seedResult.fold(
            (failure) => failure,
            (_) => null,
          );
          if (seedFailure != null) {
            emit(
              state.copyWith(
                status: OnboardingStatus.failure,
                // Back to the last question so the button works again.
                currentPageIndex: 4,
                errorMessage: 'Failed to seed Qaza history: $seedFailure',
              ),
            );
            return;
          }
        }

        if (state.startingPrayer != null) {
          final logResult = await _prayerRepository.logPrayer(
            prayerName: state.startingPrayer!,
            status: PrayerStatus.prayedOnTime,
            method: LogMethod.manual,
          );
          if (logResult.isLeft()) {
            emit(
              state.copyWith(
                status: OnboardingStatus.failure,
                // Back to the last question so the button works again.
                currentPageIndex: 4,
                errorMessage:
                    'Failed to log starting prayer: ${logResult.getLeft().toNullable()}',
              ),
            );
            return;
          }
        }

        final assignResult = await _prayerRepository.assignQazaToToday(
          settings.dailyQazaGoal,
        );
        if (assignResult.isLeft()) {
          emit(
            state.copyWith(
              status: OnboardingStatus.failure,
              // Back to the last question so the button works again.
              currentPageIndex: 4,
              errorMessage:
                  'Failed to assign daily qaza: ${assignResult.getLeft().toNullable()}',
            ),
          );
          return;
        }

        final timesResult = await _prayerTimesRepository.getPrayerTimesForDay(
          DateTime.now(),
        );
        final timesFailure = await timesResult.fold<Future<String?>>(
          (failure) async => failure.toString(),
          (times) async {
            await _backgroundTaskService.scheduleDailyPlanAtFajr(times.fajr);
            return null;
          },
        );
        if (timesFailure != null) {
          emit(
            state.copyWith(
              status: OnboardingStatus.failure,
              // Back to the last question so the button works again.
              currentPageIndex: 4,
              errorMessage: 'Failed to load prayer times: $timesFailure',
            ),
          );
          return;
        }

        if (settings.notificationsEnabled) {
          final notificationResult = await _notificationScheduler
              .configureNotifications(settings, requestPermission: true);
          settings = notificationResult.fold(
            (_) => settings.copyWith(notificationsEnabled: false),
            (updatedSettings) => updatedSettings,
          );
        }

        final finalizeResult = await _settingsRepository.saveSettings(
          settings.copyWith(onboardingComplete: true),
        );
        finalizeResult.fold(
          (failure) => emit(
            state.copyWith(
              status: OnboardingStatus.failure,
              // Back to the last question so the button works again.
              currentPageIndex: 4,
              errorMessage:
                  'Failed to complete onboarding: ${failure.toString()}',
            ),
          ),
          (_) => emit(state.copyWith(status: OnboardingStatus.success)),
        );
      } finally {
        _submitInProgress = false;
      }
    });
  }

  int _daysToSeedForAwayDuration(OnboardingAwayDuration awayDuration) {
    switch (awayDuration) {
      case OnboardingAwayDuration.skip:
        return 0;
      case OnboardingAwayDuration.fewWeeks:
        return 3;
      case OnboardingAwayDuration.fewMonths:
        return 12;
      case OnboardingAwayDuration.yearOrMore:
        return 20;
    }
  }
}
