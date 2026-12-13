/// A day joins the streak when at least one prayer was logged on it: the app
/// celebrates showing up, not perfection. An unlogged today does not break it.
({int current, int best}) computeStreak(Set<int> prayedDays, int today) {
  var best = 0;
  var run = 0;
  int? previous;
  for (final day in prayedDays.toList()..sort()) {
    run = previous != null && day == previous + 1 ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }

  var current = 0;
  var day = prayedDays.contains(today) ? today : today - 1;
  while (prayedDays.contains(day)) {
    current++;
    day--;
  }
  return (current: current, best: best);
}
