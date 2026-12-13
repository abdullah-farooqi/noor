import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/features/notifications/presentation/pages/adhan_page.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class _Repo extends Mock implements NotificationRepository {}

void main() {
  test('each prayer\'s adhan can be switched off and back on', () {
    final off = SettingsEntity.empty().withAdhan(PrayerName.fajr, false);
    expect(off.adhanOn(PrayerName.fajr), isFalse);
    expect(off.adhanOn(PrayerName.isha), isTrue);
    expect(
      off.withAdhan(PrayerName.fajr, true).adhanPrayers,
      SettingsEntity.empty().adhanPrayers,
    );
  });

  testWidgets('Stop adhan silences the alarm and leaves', (tester) async {
    final repo = _Repo();
    when(() => repo.stopAdhan(7)).thenAnswer((_) async => const Right(null));
    final router = GoRouter(
      initialLocation: '/adhan',
      routes: [
        GoRoute(
          path: '/adhan',
          builder: (_, __) => MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: AdhanPage(
              prayer: PrayerName.asr,
              notificationId: 7,
              repository: repo,
            ),
          ),
        ),
        GoRoute(path: '/dashboard', builder: (_, __) => const Text('home')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Stop adhan'));
    await tester.pumpAndSettle();

    verify(() => repo.stopAdhan(7)).called(1);
    expect(find.text('home'), findsOneWidget);
  });
}
