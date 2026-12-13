/// Friday prayer helpers.
library;

/// Sunnah acts of Friday, in the order of the day. Stored by index, so only
/// append to this list.
const List<String> fridaySunnahs = [
  'Ghusl (bath)',
  'Clean clothes and fragrance',
  'Surah al-Kahf',
  'Go early and listen to the khutbah',
  'Salawat on the Prophet',
  "Du'a in the last hour before Maghrib",
];

/// Today if it is Friday, otherwise the coming Friday.
DateTime nextFriday(DateTime from) => DateTime(
  from.year,
  from.month,
  from.day + (DateTime.friday - from.weekday) % 7,
);

/// When the congregation prays on [friday]: the mosque's time (`HH:mm`) if the
/// user set one, else the start of Dhuhr.
DateTime? jumuahTimeOn(DateTime friday, String? mosqueTime, DateTime? dhuhr) {
  final parts = mosqueTime?.split(':');
  if (parts == null || parts.length != 2) return dhuhr;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return dhuhr;
  return DateTime(friday.year, friday.month, friday.day, hour, minute);
}

/// The sunnahs ticked on [epochDay]. Ticks from an earlier Friday count as none.
Set<int> sunnahsDone(String stored, int epochDay) {
  final parts = stored.split(':');
  if (parts.length != 2 || int.tryParse(parts[0]) != epochDay) return {};
  return {
    for (final s in parts[1].split(','))
      if (int.tryParse(s) case final i?) i,
  };
}

String encodeSunnahs(int epochDay, Set<int> done) =>
    '$epochDay:${done.join(',')}';
