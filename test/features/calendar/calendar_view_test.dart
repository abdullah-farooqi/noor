import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/calendar/presentation/widgets/calendar_view.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

void main() {
  Future<List<String>> show(WidgetTester tester, DateTime today) async {
    await tester.binding.setSurfaceSize(const Size(390, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ticks = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarView(
            key: ValueKey(today),
            settings: SettingsEntity.empty(),
            today: today,
            dhuhrOn: (day) async => DateTime(day.year, day.month, day.day, 12),
            onSunnahsChanged: ticks.add,
            onOpenSettings: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ticks;
  }

  testWidgets('moves between months, picks a day and returns to today', (
    tester,
  ) async {
    await show(tester, DateTime(2027, 2, 8)); // 1 Ramadan 1448
    expect(find.text('Ramadan 1448'), findsOneWidget);

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('Shawwal 1448'), findsOneWidget);
    expect(find.text('Fasting is not allowed today.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp(', 2 Shawwal 1448')));
    await tester.pumpAndSettle();
    expect(find.text('Wednesday, 10 March 2027'), findsOneWidget);

    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(find.text('Ramadan 1448'), findsOneWidget);
  });

  testWidgets('sunnahs can be ticked on Friday only', (tester) async {
    final friday = DateTime(2026, 12, 18);
    final ticks = await show(tester, friday);
    await tester.tap(find.text('Surah al-Kahf'));
    expect(ticks, ['${localEpochDay(friday)}:2']);

    final sundayTicks = await show(tester, DateTime(2026, 12, 13));
    await tester.tap(find.text('Surah al-Kahf'));
    expect(sundayTicks, isEmpty);
    expect(find.text('You can tick these off on Friday.'), findsOneWidget);
  });
}
