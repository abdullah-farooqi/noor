import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/calendar/domain/hijri_date.dart';
import 'package:noor/features/calendar/domain/islamic_events.dart';
import 'package:noor/features/calendar/domain/jumuah.dart';

void main() {
  test('matches published Umm al-Qura dates', () {
    for (final (date, month, day, year) in [
      (DateTime(2025, 3, 1), 9, 1, 1446),
      (DateTime(2025, 6, 6), 12, 10, 1446),
      (DateTime(2026, 2, 18), 9, 1, 1447),
      (DateTime(2026, 3, 20), 10, 1, 1447),
      (DateTime(2026, 5, 27), 12, 10, 1447),
      (DateTime(2026, 6, 16), 1, 1, 1448),
      (DateTime(2027, 2, 8), 9, 1, 1448),
      (DateTime(2027, 3, 9), 10, 1, 1448),
    ]) {
      expect(hijriOf(date), (year: year, month: month, day: day));
      expect(gregorianOf(year, month, day), date);
    }
  });

  test('a sighting adjustment moves dates both ways consistently', () {
    final saudiEid = DateTime(2027, 3, 9);
    expect(hijriOf(saudiEid, adjust: -1).month, 9);
    expect(gregorianOf(1448, 10, 1, adjust: -1), DateTime(2027, 3, 10));
  });

  test('month arithmetic crosses the year', () {
    expect(addHijriMonths(1448, 12, 1), (year: 1449, month: 1));
    expect(addHijriMonths(1448, 1, -1), (year: 1447, month: 12));
  });

  test('fasting rules', () {
    String? note(int month, int day, [int weekday = DateTime.sunday]) =>
        fastingNote((year: 1448, month: month, day: day), weekday);

    expect(note(10, 1, DateTime.monday), contains('not allowed'));
    expect(note(12, 13), contains('not allowed'));
    expect(note(12, 14), contains('White day'));
    expect(note(9, 14), contains('Ramadan'));
    expect(note(1, 10), 'Recommended fast.');
    expect(note(2, 3), isNull);
    expect(note(2, 3, DateTime.thursday), contains('Thursday'));
  });

  test('upcoming events are ordered and Tashriq is listed once', () {
    final upcoming = upcomingEvents(DateTime(2026, 12, 13));
    final names = upcoming.map((u) => u.event.name).toList();
    expect(names.where((n) => n == 'Days of Tashriq'), hasLength(1));
    expect(upcoming.first.date.isBefore(upcoming.last.date), isTrue);
    expect(
      upcoming.firstWhere((u) => u.event.name == 'Ramadan begins').date,
      DateTime(2027, 2, 8),
    );
  });

  test('Friday Dhuhr is Jumuah only for those who attend', () {
    final friday = DateTime(2026, 12, 18);
    expect(PrayerName.dhuhr.nameOn(friday, attends: true), "Jumu'ah");
    expect(PrayerName.dhuhr.nameOn(friday, attends: false), 'Dhuhr');
    expect(PrayerName.asr.nameOn(friday, attends: true), 'Asr');
    expect(nextFriday(DateTime(2026, 12, 13)), friday);
    expect(nextFriday(friday), friday);
  });

  test('Friday ticks expire with their Friday', () {
    final stored = encodeSunnahs(20805, {0, 2});
    expect(sunnahsDone(stored, 20805), {0, 2});
    expect(sunnahsDone(stored, 20812), isEmpty);
    expect(sunnahsDone(encodeSunnahs(20805, {}), 20805), isEmpty);
    expect(sunnahsDone('', 20805), isEmpty);
  });

  test('the mosque time wins over Dhuhr and bad input falls back', () {
    final friday = DateTime(2026, 12, 18);
    final dhuhr = DateTime(2026, 12, 18, 12, 30);
    expect(
      jumuahTimeOn(friday, '13:15', dhuhr),
      DateTime(2026, 12, 18, 13, 15),
    );
    expect(jumuahTimeOn(friday, null, dhuhr), dhuhr);
    expect(jumuahTimeOn(friday, 'soon', dhuhr), dhuhr);
  });
}
