import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/presentation/splash_page.dart';
import 'package:noor/core/providers/prayer_provider.dart';
import 'package:provider/provider.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';
import 'package:fpdart/fpdart.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late MockSettingsRepository mockSettingsRepository;
  late MockAuthBloc mockAuthBloc;

  setUpAll(() {
    mockSettingsRepository = MockSettingsRepository();
    getIt.registerSingleton<SettingsRepository>(mockSettingsRepository);
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthBloc.close()).thenAnswer((_) async {});
  });

  testWidgets('Nūr splash screen renders the Arabic title', (
    WidgetTester tester,
  ) async {
    when(() => mockSettingsRepository.getSettings()).thenAnswer(
      (_) async => right(
        const SettingsEntity(city: 'Karachi', onboardingComplete: false),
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

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PrayerProvider(),
        child: BlocProvider<AuthBloc>.value(
          value: mockAuthBloc,
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );

    expect(find.text('نور'), findsOneWidget);
    expect(find.text('NŪR'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
  });
}
