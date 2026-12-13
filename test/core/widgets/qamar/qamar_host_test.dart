import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/widgets/qamar/qamar_host.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_tooltip_sheet.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';

void main() {
  testWidgets('QamarHost tap shows flash copy', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QamarHost(
            state: QamarState.idle,
            size: 80,
            copyLine: 'Steady presence.',
            enableTooltip: false,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Steady presence.'), findsOneWidget);

    await tester.tap(find.byType(QamarWidget));
    await tester.pump();

    expect(find.text('🌙'), findsOneWidget);

    // Flush host restore + QamarWidget copy fade timers before teardown.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('QamarHost long press opens tooltip sheet', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QamarHost(
            state: QamarState.attentive,
            size: 80,
            tooltip: const QamarTooltipData(
              state: QamarState.attentive,
              activePrayerLine: 'Today: Asr — window open now',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.longPress(find.byType(QamarWidget));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Qamar'), findsOneWidget);
    expect(find.text('Today: Asr — window open now'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
