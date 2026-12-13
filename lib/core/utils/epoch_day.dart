/// Local calendar-day helpers used consistently across Drift tables and APIs.
/// A day number is derived from the local calendar date only, so it does not
/// shift with the time of day or the UTC offset.
int localEpochDayFromYmd(int year, int month, int day) {
  return DateTime.utc(year, month, day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

/// Inverse of [localEpochDay]: the calendar date of a stored day number.
DateTime dateFromEpochDay(int epochDay) {
  final utc = DateTime.utc(1970, 1, 1 + epochDay);
  return DateTime(utc.year, utc.month, utc.day);
}

int localEpochDay(DateTime date) {
  final local = date.toLocal();
  return localEpochDayFromYmd(local.year, local.month, local.day);
}

/// Builds a stable signature for prayer-time cache invalidation.
String prayerTimesCacheSignature({
  required String city,
  required String country,
  required int method,
  required String madhab,
}) {
  return 'd2|${city.trim().toLowerCase()}|'
      '${country.trim().toLowerCase()}|'
      '$method|'
      '${madhab.trim().toUpperCase()}';
}
