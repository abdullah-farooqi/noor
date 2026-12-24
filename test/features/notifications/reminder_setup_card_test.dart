import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/notifications/presentation/widgets/reminder_setup_card.dart';

void main() {
  final asked = <String>[];

  SetupStep step(String name, {bool done = false, bool grants = true}) {
    var isDone = done;
    return SetupStep(
      title: name,
      hint: 'hint',
      isDone: () async => isDone,
      ask: () async {
        asked.add(name);
        isDone = grants;
      },
    );
  }

  Future<void> tapSetUp(WidgetTester tester, List<SetupStep> steps) async {
    asked.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReminderSetupCard(load: () async => steps)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
  }

  testWidgets('one tap asks for everything missing, in order', (tester) async {
    await tapSetUp(tester, [step('a'), step('b', done: true), step('c')]);

    expect(asked, ['a', 'c']);
    // Nothing left to do, so the card goes away.
    expect(find.text('Set up'), findsNothing);
  });

  testWidgets('stops at the first refusal and says how to fix it', (
    tester,
  ) async {
    await tapSetUp(tester, [step('a', grants: false), step('b')]);

    expect(asked, ['a']);
    expect(find.textContaining('Allow restricted settings'), findsOneWidget);
    expect(find.text('App info'), findsOneWidget);
  });
}
