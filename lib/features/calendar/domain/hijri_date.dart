import 'package:hijri/hijri_calendar.dart';

/// A date in the Umm al-Qura calendar.
typedef HijriDay = ({int year, int month, int day});

const List<String> hijriMonthNames = [
  'Muharram',
  'Safar',
  'Rabi al-Awwal',
  'Rabi al-Thani',
  'Jumada al-Ula',
  'Jumada al-Akhirah',
  'Rajab',
  "Sha'ban",
  'Ramadan',
  'Shawwal',
  "Dhu al-Qa'dah",
  'Dhu al-Hijjah',
];

const List<String> hijriMonthNamesArabic = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

/// [adjust] shifts the date to match a local moon sighting: -1 means the month
/// there began a day after it did in Saudi Arabia.
HijriDay hijriOf(DateTime date, {int adjust = 0}) {
  // Calendar arithmetic, so a daylight saving change cannot lose a day.
  final h = HijriCalendar.fromDate(
    DateTime(date.year, date.month, date.day + adjust),
  );
  return (year: h.hYear, month: h.hMonth, day: h.hDay);
}

DateTime gregorianOf(int year, int month, int day, {int adjust = 0}) {
  final g = HijriCalendar().hijriToGregorian(year, month, day);
  return DateTime(g.year, g.month, g.day - adjust);
}

int daysInHijriMonth(int year, int month) =>
    HijriCalendar().getDaysInMonth(year, month);

/// The month [offset] months away from [year]/[month].
({int year, int month}) addHijriMonths(int year, int month, int offset) {
  final index = year * 12 + (month - 1) + offset;
  return (year: index ~/ 12, month: index % 12 + 1);
}

String formatHijri(HijriDay h) =>
    '${h.day} ${hijriMonthNames[h.month - 1]} ${h.year}';
