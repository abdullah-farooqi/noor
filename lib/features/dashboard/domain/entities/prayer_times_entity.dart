import 'package:noor/core/constants/prayer_constants.dart';

class PrayerTimesEntity {
  final int date; // Epoch day
  final DateTime fajr;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const PrayerTimesEntity({
    required this.date,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  DateTime startOf(PrayerName prayer) => switch (prayer) {
    PrayerName.fajr => fajr,
    PrayerName.dhuhr => dhuhr,
    PrayerName.asr => asr,
    PrayerName.maghrib => maghrib,
    PrayerName.isha => isha,
  };

  @override
  String toString() =>
      'PrayerTimesEntity(date: $date, fajr: $fajr, dhuhr: $dhuhr, asr: $asr, maghrib: $maghrib, isha: $isha)';
}
