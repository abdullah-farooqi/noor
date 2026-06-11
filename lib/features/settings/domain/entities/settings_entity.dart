class SettingsEntity {
  final String? name;
  final String city;
  final String? country;
  final int calculationMethod;
  final String madhab;
  final int dailyQazaGoal;
  final bool streaksVisible;
  final bool notificationsEnabled;
  final bool exactAlarmPermitted;
  final bool batteryWhitelistConfirmed;
  final bool onboardingComplete;
  final int? lastGraceModeResetDate; // Epoch day when weekly stats were reset

  const SettingsEntity({
    this.name,
    required this.city,
    this.country,
    this.calculationMethod = 1, // Default: Karachi
    this.madhab = 'HANAFI',
    this.dailyQazaGoal = 1,
    this.streaksVisible = false,
    this.notificationsEnabled = true,
    this.exactAlarmPermitted = false,
    this.batteryWhitelistConfirmed = false,
    this.onboardingComplete = false,
    this.lastGraceModeResetDate,
  });

  SettingsEntity copyWith({
    String? name,
    String? city,
    String? country,
    int? calculationMethod,
    String? madhab,
    int? dailyQazaGoal,
    bool? streaksVisible,
    bool? notificationsEnabled,
    bool? exactAlarmPermitted,
    bool? batteryWhitelistConfirmed,
    bool? onboardingComplete,
    int? lastGraceModeResetDate,
  }) {
    return SettingsEntity(
      name: name ?? this.name,
      city: city ?? this.city,
      country: country ?? this.country,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      dailyQazaGoal: dailyQazaGoal ?? this.dailyQazaGoal,
      streaksVisible: streaksVisible ?? this.streaksVisible,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      exactAlarmPermitted: exactAlarmPermitted ?? this.exactAlarmPermitted,
      batteryWhitelistConfirmed:
          batteryWhitelistConfirmed ?? this.batteryWhitelistConfirmed,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      lastGraceModeResetDate:
          lastGraceModeResetDate ?? this.lastGraceModeResetDate,
    );
  }

  factory SettingsEntity.empty() {
    return const SettingsEntity(city: '');
  }
}
