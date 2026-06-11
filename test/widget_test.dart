import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/presentation/splash_page.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository mockSettingsRepository;

  setUpAll(() {
    mockSettingsRepository = MockSettingsRepository();
    // Register it in getIt
    getIt.registerSingleton<SettingsRepository>(mockSettingsRepository);
  });

  testWidgets('Nūr splash screen renders the Arabic title', (
    WidgetTester tester,
  ) async {
    when(() => mockSettingsRepository.getSettings()).thenAnswer(
      (_) async => right(
        const SettingsEntity(city: 'Karachi', onboardingComplete: true),
      ),
    );

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SplashPage()),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const SizedBox(),
        ),
      ],
    );

    // Build our app and trigger a frame.
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    // Verify the Arabic logo text is shown on the splash screen
    expect(find.text('نور'), findsOneWidget);
    expect(find.text('NŪR'), findsOneWidget);

    // Settle the 1 second timer to avoid the "timer pending" exception
    await tester.pump(const Duration(seconds: 2));
  });
}
