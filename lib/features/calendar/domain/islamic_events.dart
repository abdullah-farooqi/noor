import 'package:noor/features/calendar/domain/hijri_date.dart';

enum EventKind {
  /// A day of celebration or note.
  occasion,

  /// Fasting is recommended.
  fast,

  /// Fasting is obligatory.
  ramadan,

  /// Fasting is not allowed.
  noFast,
}

class IslamicEvent {
  const IslamicEvent(
    this.month,
    this.day,
    this.name,
    this.kind,
    this.note, {
    this.observedBySome = false,
  });

  final int month;
  final int day;
  final String name;
  final EventKind kind;
  final String note;

  /// Marked by some Muslim communities and not by others.
  final bool observedBySome;
}

/// Dated events of the Hijri year. An Islamic day begins at sunset, so a
/// "night" event starts on the evening before the date shown.
const List<IslamicEvent> islamicEvents = [
  IslamicEvent(
    1,
    1,
    'Islamic New Year',
    EventKind.occasion,
    'The first day of the Hijri year.',
  ),
  IslamicEvent(1, 9, "Tasu'a", EventKind.fast, 'Fasted together with Ashura.'),
  IslamicEvent(
    1,
    10,
    'Ashura',
    EventKind.fast,
    'A recommended fast. Musa and his people were saved on this day.',
  ),
  IslamicEvent(
    3,
    12,
    'Mawlid al-Nabi',
    EventKind.occasion,
    'Remembrance of the birth of the Prophet.',
    observedBySome: true,
  ),
  IslamicEvent(
    7,
    27,
    "Isra and Mi'raj",
    EventKind.occasion,
    'The Night Journey and Ascension.',
    observedBySome: true,
  ),
  IslamicEvent(
    8,
    15,
    "Mid-Sha'ban",
    EventKind.occasion,
    'The night of the middle of Sha\'ban.',
    observedBySome: true,
  ),
  IslamicEvent(
    9,
    1,
    'Ramadan begins',
    EventKind.ramadan,
    'The month of fasting. Tarawih starts the evening before.',
  ),
  IslamicEvent(
    9,
    21,
    'Last ten nights',
    EventKind.ramadan,
    'Seek Laylat al-Qadr, especially on the odd nights.',
  ),
  IslamicEvent(
    9,
    27,
    '27th of Ramadan',
    EventKind.ramadan,
    'Many hope for Laylat al-Qadr on this night.',
  ),
  IslamicEvent(
    10,
    1,
    'Eid al-Fitr',
    EventKind.noFast,
    'Give Zakat al-Fitr before the Eid prayer.',
  ),
  IslamicEvent(
    10,
    2,
    'Six fasts of Shawwal',
    EventKind.fast,
    'Any six days of Shawwal after Eid.',
  ),
  IslamicEvent(
    12,
    1,
    'First ten days of Dhu al-Hijjah',
    EventKind.occasion,
    'Days in which good deeds are especially loved.',
  ),
  IslamicEvent(
    12,
    8,
    'Day of Tarwiyah',
    EventKind.occasion,
    'The Hajj rites begin.',
  ),
  IslamicEvent(
    12,
    9,
    'Day of Arafah',
    EventKind.fast,
    'A highly recommended fast for those not on Hajj.',
  ),
  IslamicEvent(
    12,
    10,
    'Eid al-Adha',
    EventKind.noFast,
    'The Eid prayer, then the sacrifice.',
  ),
  IslamicEvent(
    12,
    11,
    'Days of Tashriq',
    EventKind.noFast,
    'Days of eating, drinking and remembering God.',
  ),
  IslamicEvent(
    12,
    12,
    'Days of Tashriq',
    EventKind.noFast,
    'Days of eating, drinking and remembering God.',
  ),
  IslamicEvent(
    12,
    13,
    'Days of Tashriq',
    EventKind.noFast,
    'Days of eating, drinking and remembering God.',
  ),
];

/// The 13th to 15th of a month, fasted by many each month.
bool isWhiteDay(HijriDay h) =>
    h.day >= 13 &&
    h.day <= 15 &&
    h.month != 9 &&
    // The 13th of Dhu al-Hijjah is a day of Tashriq.
    !(h.month == 12 && h.day == 13);

List<IslamicEvent> eventsOn(HijriDay h) => [
  for (final e in islamicEvents)
    if (e.month == h.month && e.day == h.day) e,
];

/// What the fasting rules say about one day, or null when nothing applies.
String? fastingNote(HijriDay h, int weekday) {
  if (eventsOn(h).any((e) => e.kind == EventKind.noFast)) {
    return 'Fasting is not allowed today.';
  }
  if (h.month == 9) return 'Obligatory fast of Ramadan.';
  if (eventsOn(h).any((e) => e.kind == EventKind.fast && e.month != 10)) {
    return 'Recommended fast.';
  }
  if (isWhiteDay(h)) return 'White day: a recommended fast.';
  if (weekday == DateTime.monday) return 'Monday is a recommended fast.';
  if (weekday == DateTime.thursday) return 'Thursday is a recommended fast.';
  return null;
}

/// Events from [from] for the next [days] days, in date order. A run of days
/// with the same name is listed once.
List<({DateTime date, IslamicEvent event})> upcomingEvents(
  DateTime from, {
  int adjust = 0,
  int days = 355,
}) {
  final result = <({DateTime date, IslamicEvent event})>[];
  for (var i = 0; i < days; i++) {
    final date = DateTime(from.year, from.month, from.day + i);
    for (final event in eventsOn(hijriOf(date, adjust: adjust))) {
      if (result.isEmpty || result.last.event.name != event.name) {
        result.add((date: date, event: event));
      }
    }
  }
  return result;
}
