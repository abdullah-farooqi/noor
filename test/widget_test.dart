import 'package:flutter_test/flutter_test.dart';

import 'package:noor/main.dart';

void main() {
  testWidgets('Nūr splash screen renders the Arabic title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const NurApp());

    // Verify the Arabic logo text is shown on the splash screen
    expect(find.text('نور'), findsOneWidget);
    expect(find.text('Nūr'), findsOneWidget);
  });
}
