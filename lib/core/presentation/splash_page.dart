import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/providers/prayer_provider.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final DateTime _startTime;
  static const _minSplashDuration = Duration.zero;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onAuthState(context, context.read<AuthBloc>().state);
    });
  }

  Future<void> _navigateWithDelay(void Function() navigate) async {
    if (_isNavigating) return;
    _isNavigating = true;
    final elapsed = DateTime.now().difference(_startTime);
    if (elapsed < _minSplashDuration) {
      await Future.delayed(_minSplashDuration - elapsed);
    }
    if (mounted) {
      navigate();
    }
  }

  void _onAuthState(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      _navigateWithDelay(() => context.go('/auth/welcome'));
    } else if (state is AuthGuest || state is AuthAuthenticated) {
      final onboardingComplete = state is AuthGuest
          ? state.onboardingComplete
          : (state as AuthAuthenticated).onboardingComplete;

      _navigateWithDelay(() {
        context.read<PrayerProvider>().initialize();
        final actions = getIt<NotificationActionHandler>();
        final launch = actions.launchRoute;
        actions.launchRoute = null;
        context.go(
          onboardingComplete ? launch ?? '/dashboard' : '/onboarding',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: _onAuthState,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthErrorState) {
              return _buildErrorBody(context, state.message);
            }

            return _buildLogoBody(state is AuthLoading);
          },
        ),
      ),
    );
  }

  Widget _buildLogoBody(bool isLoading) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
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
          if (isLoading) ...[
            const SizedBox(height: AppSpacing.section),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorBody(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.storage_outlined,
              size: 48,
              color: AppColors.missedState,
            ),
            const SizedBox(height: AppSpacing.standard),
            Text(
              'Unable to load your data',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.missedState,
                  ),
            ),
            const SizedBox(height: AppSpacing.section),
            ElevatedButton(
              onPressed: () {
                context.read<AuthBloc>().add(AuthRetryRequested());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
