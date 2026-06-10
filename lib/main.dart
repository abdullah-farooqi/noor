import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:noor/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise timezone data (required for notification scheduling)
  tz.initializeTimeZones();

  // Bootstrap dependency injection graph
  configureDependencies();

  // Lock to portrait orientation (prayer app — no landscape needed for MVP)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const NurApp());
}

class NurApp extends StatelessWidget {
  const NurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nūr',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2D5A4A), // Deep Forest Green
          onPrimary: Colors.white,
          secondary: Color(0xFFD4A373), // Warm Sand
          onSecondary: Color(0xFF1C1C1C),
          surface: Color(0xFFFDFCF8), // Warm White
          error: Color(0xFFB85C5C), // Muted Red
        ),
      ),
      routerConfig: _router,
    );
  }
}

/// Placeholder router — full routing wired in Sprint 3 (Presentation Layer).
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const _SplashPlaceholder(),
    ),
  ],
);

/// Temporary splash screen until the onboarding / dashboard screens are built.
class _SplashPlaceholder extends StatelessWidget {
  const _SplashPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF8),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'نور',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: const Color(0xFF2D5A4A),
                    fontSize: 64,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nūr',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF2D5A4A),
                    letterSpacing: 4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
