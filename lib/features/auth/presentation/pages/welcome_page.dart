import 'package:flutter/material.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import '../bloc/auth_bloc.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthGuest) {
          HapticsHelper.mediumImpact();
          if (state.onboardingComplete) {
            context.go('/dashboard');
          } else {
            context.go('/onboarding');
          }
        } else if (state is AuthAuthenticated) {
          HapticsHelper.mediumImpact();
          if (state.onboardingComplete) {
            context.go('/dashboard');
          } else {
            context.go('/onboarding');
          }
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(flex: 2),

                    const Center(
                      child: QamarWidget(
                        state: QamarState.welcome,
                        size: 180,
                        showCopy: false,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.major),

                    // Arabic logo
                    const Center(
                      child: Text(
                        'نور',
                        style: TextStyle(
                          fontFamily: AppTheme.arabicFontFamily,
                          fontSize: 64,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.tight),

                    // English title / slogan
                    Text(
                      'Rebuild your prayers,\none salah at a time.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontFamily: 'Rubik',
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                    ),

                    const Spacer(flex: 3),

                    // Action Buttons
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      HapticsHelper.lightImpact();
                                      context.push('/auth/sign-up');
                                    },
                              child: const Text('Create an Account'),
                            ),
                            const SizedBox(height: AppSpacing.standard),
                            OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      HapticsHelper.lightImpact();
                                      context.push('/auth/sign-in');
                                    },
                              child: const Text('Sign In'),
                            ),
                            const SizedBox(height: AppSpacing.section),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      HapticsHelper.lightImpact();
                                      context
                                          .read<AuthBloc>()
                                          .add(AuthGuestContinueRequested());
                                    },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Continue without account',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'your data stays on this device only',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.missedState,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const Spacer(flex: 1),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
