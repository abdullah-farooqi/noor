import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:noor/features/qibla/presentation/pages/qibla_page.dart';

void main() {
  testWidgets('tells the user which way to turn', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QiblaPage(
          locate: () async => const LatLng(24.86, 67.01),
          headings: Stream.value(248),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Turn right 20°'), findsOneWidget);
  });

  testWidgets('explains how to fix a missing location', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: QiblaPage(locate: () async => null)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Allow location'), findsOneWidget);
  });

  testWidgets('switches to a map with a line to the Kaaba', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QiblaPage(
          locate: () async => const LatLng(24.86, 67.01),
          headings: const Stream.empty(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map'));
    await tester.pump();

    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
  });
}
