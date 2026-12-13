import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/dashboard/domain/services/streak.dart';

void main() {
  test('unlogged today keeps yesterday\'s streak alive', () {
    expect(computeStreak({8, 9}, 10), (current: 2, best: 2));
  });

  test('a skipped day restarts the current streak but keeps the best', () {
    expect(computeStreak({1, 2, 3, 5}, 5), (current: 1, best: 3));
  });

  test('nothing logged', () {
    expect(computeStreak({}, 5), (current: 0, best: 0));
  });
}
