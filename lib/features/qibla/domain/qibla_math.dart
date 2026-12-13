import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

const double _kaabaLat = 21.4225;
const double _kaabaLng = 39.8262;

const LatLng kaaba = LatLng(_kaabaLat, _kaabaLng);

/// Great-circle bearing to the Kaaba, in degrees clockwise from true north.
double qiblaBearing(double latitude, double longitude) {
  const rad = math.pi / 180;
  final lat = latitude * rad;
  final dLng = (_kaabaLng - longitude) * rad;
  final y = math.sin(dLng) * math.cos(_kaabaLat * rad);
  final x =
      math.cos(lat) * math.sin(_kaabaLat * rad) -
      math.sin(lat) * math.cos(_kaabaLat * rad) * math.cos(dLng);
  return (math.atan2(y, x) / rad + 360) % 360;
}

/// Shortest turn from [heading] to [bearing]: positive means turn right.
double qiblaTurn(double bearing, double heading) =>
    (bearing - heading + 540) % 360 - 180;

/// Great-circle path from [from] to the Kaaba, for drawing on a map. The first
/// steps are short so the line is accurate when zoomed in to street level.
List<LatLng> qiblaPath(LatLng from) {
  const distance = Distance(calculator: Haversine(), roundResult: false);
  final total = distance(from, kaaba);
  final bearing = distance.bearing(from, kaaba);
  return [
    from,
    for (final meters in [
      100.0,
      1000.0,
      10000.0,
      for (var i = 1; i < 64; i++) total * i / 64,
    ]..sort())
      if (meters < total) distance.offset(from, meters, bearing),
    kaaba,
  ];
}
