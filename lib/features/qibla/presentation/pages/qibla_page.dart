import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/widgets/load_failure.dart';
import 'package:noor/features/qibla/domain/qibla_math.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

/// Device position, or the saved city when GPS is not available.
Future<LatLng?> _locate() async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      final at =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 10),
          );
      return LatLng(at.latitude, at.longitude);
    }
  } catch (e) {
    debugPrint('Qibla: GPS unavailable, trying the saved city: $e');
  }
  try {
    final settings = await getIt<SettingsRepository>().getSettings();
    final city = settings.fold((_) => '', (s) => s.city);
    if (city.isEmpty) return null;
    final found = await locationFromAddress(city);
    if (found.isEmpty) return null;
    return LatLng(found.first.latitude, found.first.longitude);
  } catch (e) {
    debugPrint('Qibla: could not look up the saved city: $e');
    return null;
  }
}

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key, this.locate = _locate, this.headings});

  final Future<LatLng?> Function() locate;

  /// Compass headings in degrees. Defaults to the device sensor.
  final Stream<double?>? headings;

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  late Future<LatLng?> _position = widget.locate();
  late final Stream<double?>? _headings =
      widget.headings ?? FlutterCompass.events?.map((e) => e.heading);
  bool _wasAligned = false;
  bool _showMap = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Qibla')),
      body: FutureBuilder<LatLng?>(
        future: _position,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final at = snapshot.data;
          if (at == null) {
            return LoadFailure(
              message:
                  'Allow location, or add your city in Settings, to find '
                  'the Qibla.',
              onRetry: () => setState(() {
                _position = widget.locate();
              }),
            );
          }
          final bearing = qiblaBearing(at.latitude, at.longitude);
          return Column(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Compass')),
                  ButtonSegment(value: true, label: Text('Map')),
                ],
                selected: {_showMap},
                onSelectionChanged: (selection) =>
                    setState(() => _showMap = selection.first),
              ),
              const SizedBox(height: AppSpacing.tight),
              Expanded(
                child: _showMap
                    ? _QiblaMap(at: at)
                    : StreamBuilder<double?>(
                        stream: _headings,
                        builder: (context, heading) =>
                            _body(bearing, heading.data),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(double bearing, double? heading) {
    final turn = heading == null ? null : qiblaTurn(bearing, heading);
    final aligned = turn != null && turn.abs() <= 3;
    if (aligned && !_wasAligned) HapticsHelper.mediumImpact();
    _wasAligned = aligned;

    final String guidance;
    if (turn == null) {
      guidance =
          'No compass reading. Face ${bearing.round()}° clockwise from '
          'north.';
    } else if (aligned) {
      guidance = 'You are facing the Qibla';
    } else {
      guidance = 'Turn ${turn > 0 ? 'right' : 'left'} ${turn.abs().round()}°';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Column(
          children: [
            Icon(
              Icons.arrow_drop_down,
              size: 48,
              color: aligned ? AppColors.primary : AppColors.outline,
            ),
            AspectRatio(
              aspectRatio: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: CustomPaint(
                  painter: _DialPainter(
                    heading: heading ?? 0,
                    bearing: bearing,
                    aligned: aligned,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.major),
            Semantics(
              liveRegion: true,
              child: Text(
                guidance,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Text(
              'Hold the phone flat, away from metal. If the needle drifts, move '
              'it in a figure 8.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.missedState),
            ),
          ],
        ),
      ),
    );
  }
}

class _QiblaMap extends StatelessWidget {
  const _QiblaMap({required this.at});

  final LatLng at;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: at,
              initialZoom: 17,
              minZoom: 2,
              maxZoom: 19,
              // North stays up so the line can be matched to the streets.
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                // OpenStreetMap asks every app to identify itself.
                userAgentPackageName: 'noor_prayer_companion',
                tileBuilder: AppColors.isDark ? darkModeTileBuilder : null,
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: qiblaPath(at),
                    strokeWidth: 4,
                    color: AppColors.primary,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: at,
                    child: Icon(
                      Icons.my_location,
                      color: AppColors.primary,
                      semanticLabel: 'You',
                    ),
                  ),
                  Marker(
                    point: kaaba,
                    child: Icon(
                      Icons.mosque,
                      color: AppColors.primary,
                      semanticLabel: 'Kaaba',
                    ),
                  ),
                ],
              ),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Text(
            'The line points to the Kaaba. North is up, so match it to the '
            'streets around you. The map needs internet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.missedState),
          ),
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.heading,
    required this.bearing,
    required this.aligned,
  });

  final double heading;
  final double bearing;
  final bool aligned;
  final bool dark = AppColors.isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const rad = math.pi / 180;
    final r = size.shortestSide / 2 - 4;
    canvas.translate(size.width / 2, size.height / 2);

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()..color = AppColors.surfaceVariant,
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = aligned ? 6 : 2
        ..color = aligned ? AppColors.primary : AppColors.outline,
    );

    canvas.rotate(-heading * rad);
    final tick = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 2;
    for (var d = 0; d < 360; d += 15) {
      final long = d % 90 == 0;
      final dir = Offset(math.sin(d * rad), -math.cos(d * rad));
      canvas.drawLine(dir * (r - (long ? 16 : 8)), dir * (r - 3), tick);
    }
    final north = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(
          color: AppColors.primary,
          fontFamily: 'Rubik',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    north.paint(canvas, Offset(-north.width / 2, -r + 20));

    // Needle and Kaaba marker.
    canvas.rotate(bearing * rad);
    canvas.drawLine(
      Offset.zero,
      Offset(0, -r * 0.55),
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final kaaba = Rect.fromCenter(
      center: Offset(0, -r * 0.68),
      width: r * 0.20,
      height: r * 0.20,
    );
    canvas.drawRect(kaaba, Paint()..color = const Color(0xFF1C1B19));
    // Edge so the black cube still reads on a dark dial.
    canvas.drawRect(
      kaaba,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.secondary,
    );
    canvas.drawRect(
      Rect.fromLTWH(kaaba.left, kaaba.top + r * 0.04, kaaba.width, r * 0.03),
      Paint()..color = AppColors.secondary,
    );
    canvas.drawCircle(Offset.zero, 7, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.heading != heading ||
      old.bearing != bearing ||
      old.aligned != aligned ||
      old.dark != dark;
}
