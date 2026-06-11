import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    // Artificial delay to make the transition smooth and show the premium branding
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final repository = getIt<SettingsRepository>();
    final result = await repository.getSettings();

    result.fold(
      (_) {
        // If error, assume onboarding needs to be completed
        context.go('/onboarding');
      },
      (settings) {
        if (settings.onboardingComplete) {
          context.go('/dashboard');
        } else {
          context.go('/onboarding');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'نور',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 80,
                color: AppColors.primary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Text(
              'NŪR',
              style: TextStyle(
                fontFamily: 'Rubik',
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
