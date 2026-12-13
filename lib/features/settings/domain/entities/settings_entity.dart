import 'package:noor/core/constants/prayer_constants.dart';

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
  final bool locationManualOverride;
  final int? lastGraceModeResetDate; // Epoch day when weekly stats were reset

  // --- New fields ---
  final String? firebaseUid;
  final String? email;
  final String? displayName;
  final bool isGuest;
  final bool hasExistingQaza;
  final bool enableQazaReminders;
  final DateTime? createdAt;
  final bool graceModeEnabled;
  final String? prayerTimesCacheSignature;
  final bool prayerGateEnabled;
  final bool systemOverlayEnabled;
  final bool systemOverlayPermissionGranted;
  final String? lastGraceBypassed;
  final String blockedAppPackagesJson;

  /// Comma-separated [PrayerName.dbValue]s that ring the adhan.
  final String adhanPrayers;

  /// Sound picked by the user; empty means the phone's alarm sound.
  final String adhanSound;

  /// Days added to the Umm al-Qura date to match the local moon sighting.
  final int hijriAdjustment;
  final bool jumuahEnabled;

  /// The mosque's Jumu'ah time as `HH:mm`; null means the start of Dhuhr.
  final String? jumuahTime;
  final bool jumuahReminder;
  final bool kahfReminder;
  final bool eventReminders;

  /// Friday sunnahs ticked off, as `epochDay:index,index`.
  final String jumuahDone;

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
    this.locationManualOverride = false,
    this.lastGraceModeResetDate,
    this.firebaseUid,
    this.email,
    this.displayName,
    this.isGuest = false,
    this.hasExistingQaza = false,
    this.enableQazaReminders = true,
    this.createdAt,
    this.graceModeEnabled = true,
    this.prayerTimesCacheSignature,
    this.prayerGateEnabled = false,
    this.systemOverlayEnabled = false,
    this.systemOverlayPermissionGranted = false,
    this.lastGraceBypassed,
    this.blockedAppPackagesJson = '[]',
    this.adhanPrayers = 'FAJR,DHUHR,ASR,MAGHRIB,ISHA',
    this.adhanSound = '',
    this.hijriAdjustment = 0,
    this.jumuahEnabled = true,
    this.jumuahTime,
    this.jumuahReminder = true,
    this.kahfReminder = false,
    this.eventReminders = false,
    this.jumuahDone = '',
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
    bool? locationManualOverride,
    int? lastGraceModeResetDate,
    String? firebaseUid,
    String? email,
    String? displayName,
    bool? isGuest,
    bool? hasExistingQaza,
    bool? enableQazaReminders,
    DateTime? createdAt,
    bool? graceModeEnabled,
    String? prayerTimesCacheSignature,
    bool? prayerGateEnabled,
    bool? systemOverlayEnabled,
    bool? systemOverlayPermissionGranted,
    String? lastGraceBypassed,
    String? blockedAppPackagesJson,
    String? adhanPrayers,
    String? adhanSound,
    int? hijriAdjustment,
    bool? jumuahEnabled,
    String? jumuahTime,
    bool? jumuahReminder,
    bool? kahfReminder,
    bool? eventReminders,
    String? jumuahDone,
    bool clearJumuahTime = false,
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
      locationManualOverride:
          locationManualOverride ?? this.locationManualOverride,
      lastGraceModeResetDate:
          lastGraceModeResetDate ?? this.lastGraceModeResetDate,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isGuest: isGuest ?? this.isGuest,
      hasExistingQaza: hasExistingQaza ?? this.hasExistingQaza,
      enableQazaReminders: enableQazaReminders ?? this.enableQazaReminders,
      createdAt: createdAt ?? this.createdAt,
      graceModeEnabled: graceModeEnabled ?? this.graceModeEnabled,
      prayerTimesCacheSignature:
          prayerTimesCacheSignature ?? this.prayerTimesCacheSignature,
      prayerGateEnabled: prayerGateEnabled ?? this.prayerGateEnabled,
      systemOverlayEnabled: systemOverlayEnabled ?? this.systemOverlayEnabled,
      systemOverlayPermissionGranted:
          systemOverlayPermissionGranted ?? this.systemOverlayPermissionGranted,
      lastGraceBypassed: lastGraceBypassed ?? this.lastGraceBypassed,
      blockedAppPackagesJson:
          blockedAppPackagesJson ?? this.blockedAppPackagesJson,
      adhanPrayers: adhanPrayers ?? this.adhanPrayers,
      adhanSound: adhanSound ?? this.adhanSound,
      hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
      jumuahEnabled: jumuahEnabled ?? this.jumuahEnabled,
      jumuahTime: clearJumuahTime ? null : jumuahTime ?? this.jumuahTime,
      jumuahReminder: jumuahReminder ?? this.jumuahReminder,
      kahfReminder: kahfReminder ?? this.kahfReminder,
      eventReminders: eventReminders ?? this.eventReminders,
      jumuahDone: jumuahDone ?? this.jumuahDone,
    );
  }

  bool adhanOn(PrayerName prayer) =>
      adhanPrayers.split(',').contains(prayer.dbValue);

  SettingsEntity withAdhan(PrayerName prayer, bool on) => copyWith(
    adhanPrayers: [
      for (final p in PrayerName.values)
        if (p == prayer ? on : adhanOn(p)) p.dbValue,
    ].join(','),
  );

  factory SettingsEntity.empty() {
    return const SettingsEntity(city: '', dailyQazaGoal: 1);
  }
}
