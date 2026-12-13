import 'package:latlong2/latlong.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/qibla/domain/qibla_math.dart';

void main() {
  test('bearing matches published values', () {
    expect(qiblaBearing(24.86, 67.01), closeTo(267.7, 1)); // Karachi
    expect(qiblaBearing(51.507, -0.128), closeTo(119, 1)); // London
    expect(qiblaBearing(40.71, -74.0), closeTo(58.5, 1)); // New York
  });

  test('turn takes the short way across north', () {
    expect(qiblaTurn(10, 350), closeTo(20, 0.001));
    expect(qiblaTurn(350, 10), closeTo(-20, 0.001));
  });

  test('the map path runs from the user to the Kaaba along the bearing', () {
    const karachi = LatLng(24.86, 67.01);
    final path = qiblaPath(karachi);

    expect(path.first, karachi);
    expect(path.last, kaaba);
    // The first step must agree with the compass bearing.
    expect(
      (const Distance().bearing(karachi, path[1]) + 360) % 360,
      closeTo(qiblaBearing(24.86, 67.01), 0.5),
    );
  });
}
