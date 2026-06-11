import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/qaza/domain/repositories/qaza_repository.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:noor/features/notifications/domain/services/notification_scheduler_service.dart';

enum OnboardingAwayDuration {
  skip,
  fewWeeks, // ~15 items (3 full days)
  fewMonths, // ~60 items (12 full days)
  yearOrMore, // ~100 items (20 full days)
}

enum OnboardingStatus { initial, loading, success, failure }

class OnboardingState {
  final String name;
  final String city;
  final String country;
  final int calculationMethod;
  final String madhab;
  final int dailyQazaGoal;
  final bool notificationsEnabled;
  final OnboardingAwayDuration awayDuration;
  final int currentPageIndex;
  final OnboardingStatus status;
  final String? errorMessage;

  const OnboardingState({
    this.name = '',
    this.city = '',
    this.country = '',
    this.calculationMethod = 1, // Karachi default
    this.madhab = 'HANAFI',
    this.dailyQazaGoal = 1,
    this.notificationsEnabled = true,
    this.awayDuration = OnboardingAwayDuration.skip,
    this.currentPageIndex = 0,
    this.status = OnboardingStatus.initial,
    this.errorMessage,
  });

  OnboardingState copyWith({
    String? name,
    String? city,
    String? country,
    int? calculationMethod,
    String? madhab,
    int? dailyQazaGoal,
    bool? notificationsEnabled,
    OnboardingAwayDuration? awayDuration,
    int? currentPageIndex,
    OnboardingStatus? status,
    String? errorMessage,
  }) {
    return OnboardingState(
      name: name ?? this.name,
      city: city ?? this.city,
      country: country ?? this.country,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      dailyQazaGoal: dailyQazaGoal ?? this.dailyQazaGoal,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      awayDuration: awayDuration ?? this.awayDuration,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

abstract class OnboardingEvent {}

class OnboardingNextPage extends OnboardingEvent {}

class OnboardingPrevPage extends OnboardingEvent {}

class OnboardingUpdateProfile extends OnboardingEvent {
  final String name;
  final String city;
  final String country;

  OnboardingUpdateProfile({
    required this.name,
    required this.city,
    required this.country,
  });
}

class OnboardingUpdatePreferences extends OnboardingEvent {
  final String madhab;
  final int calculationMethod;
  final int dailyQazaGoal;

  OnboardingUpdatePreferences({
    required this.madhab,
    required this.calculationMethod,
    required this.dailyQazaGoal,
  });
}

class OnboardingUpdateNotificationSettings extends OnboardingEvent {
  final bool notificationsEnabled;
  final OnboardingAwayDuration awayDuration;

  OnboardingUpdateNotificationSettings({
    required this.notificationsEnabled,
    required this.awayDuration,
  });
}

class OnboardingSubmit extends OnboardingEvent {}

@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final SettingsRepository _settingsRepository;
  final QazaRepository _qazaRepository;
  final NotificationSchedulerService _notificationScheduler;

  OnboardingBloc(
    this._settingsRepository,
    this._qazaRepository,
    this._notificationScheduler,
  ) : super(const OnboardingState()) {
    on<OnboardingNextPage>((event, emit) {
      emit(state.copyWith(currentPageIndex: state.currentPageIndex + 1));
    });

    on<OnboardingPrevPage>((event, emit) {
      if (state.currentPageIndex > 0) {
        emit(state.copyWith(currentPageIndex: state.currentPageIndex - 1));
      }
    });

    on<OnboardingUpdateProfile>((event, emit) {
      emit(
        state.copyWith(
          name: event.name,
          city: event.city,
          country: event.country,
        ),
      );
    });

    on<OnboardingUpdatePreferences>((event, emit) {
      emit(
        state.copyWith(
          madhab: event.madhab,
          calculationMethod: event.calculationMethod,
          dailyQazaGoal: event.dailyQazaGoal,
        ),
      );
    });

    on<OnboardingUpdateNotificationSettings>((event, emit) {
      emit(
        state.copyWith(
          notificationsEnabled: event.notificationsEnabled,
          awayDuration: event.awayDuration,
        ),
      );
    });

    on<OnboardingSubmit>((event, emit) async {
      emit(state.copyWith(status: OnboardingStatus.loading));

      // 1. Save preferences
      var settings = SettingsEntity(
        name: state.name.trim().isEmpty ? null : state.name.trim(),
        city: state.city.trim(),
        country: state.country.trim().isEmpty ? null : state.country.trim(),
        calculationMethod: state.calculationMethod,
        madhab: state.madhab,
        dailyQazaGoal: state.dailyQazaGoal,
        notificationsEnabled: state.notificationsEnabled,
        onboardingComplete: true,
      );

      if (settings.notificationsEnabled) {
        final notificationResult = await _notificationScheduler
            .configureNotifications(settings, requestPermission: true);
        final failed = notificationResult.fold(
          (failure) {
            emit(
              state.copyWith(
                status: OnboardingStatus.failure,
                errorMessage:
                    'Failed to configure notifications: ${failure.toString()}',
              ),
            );
            return true;
          },
          (updatedSettings) {
            settings = updatedSettings;
            return false;
          },
        );
        if (failed) return;
      }

      final saveResult = await _settingsRepository.saveSettings(settings);

      await saveResult.fold(
        (failure) async {
          emit(
            state.copyWith(
              status: OnboardingStatus.failure,
              errorMessage: 'Failed to save settings: ${failure.toString()}',
            ),
          );
        },
        (_) async {
          // 2. Seed Qaza items if requested
          int daysToSeed = 0;
          switch (state.awayDuration) {
            case OnboardingAwayDuration.skip:
              daysToSeed = 0;
              break;
            case OnboardingAwayDuration.fewWeeks:
              daysToSeed = 3;
              break;
            case OnboardingAwayDuration.fewMonths:
              daysToSeed = 12;
              break;
            case OnboardingAwayDuration.yearOrMore:
              daysToSeed = 20;
              break;
          }

          if (daysToSeed > 0) {
            final now = DateTime.now();
            final todayEpoch = now.toLocal().millisecondsSinceEpoch ~/ 86400000;

            // Seed full days of missed prayers spread backwards in time
            // To ensure oldest-first FIFO order matches chronological dates
            for (int dayOffset = daysToSeed; dayOffset >= 1; dayOffset--) {
              final targetDay = todayEpoch - dayOffset;
              for (final prayer in kDailyPrayers) {
                await _qazaRepository.addQazaItem(prayer, targetDay);
              }
            }
          }

          // 3. Mark onboarding complete in DB
          final onboardingResult = await _settingsRepository
              .setOnboardingComplete(true);
          onboardingResult.fold(
            (failure) => emit(
              state.copyWith(
                status: OnboardingStatus.failure,
                errorMessage:
                    'Failed to complete onboarding: ${failure.toString()}',
              ),
            ),
            (_) => emit(state.copyWith(status: OnboardingStatus.success)),
          );
        },
      );
    });
  }
}
