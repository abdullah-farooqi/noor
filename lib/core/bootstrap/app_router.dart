import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/presentation/navigation_scaffold.dart';
import 'package:noor/core/presentation/splash_page.dart';
import 'package:noor/core/router/go_router_refresh_stream.dart';
import 'package:noor/core/router/guards/prayer_gate_guard.dart';
import 'package:noor/features/adhan/domain/entities/adhan_preference.dart';
import 'package:noor/features/adhan/presentation/pages/adhan_alarm_screen.dart';
import 'package:noor/features/adhan/presentation/pages/adhan_settings_page.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/auth/presentation/bloc/auth_event.dart';
import 'package:noor/features/auth/presentation/pages/sign_in_page.dart';
import 'package:noor/features/auth/presentation/pages/sign_up_page.dart';
import 'package:noor/features/auth/presentation/pages/welcome_page.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:noor/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:noor/features/notifications/domain/services/notification_action_handler.dart';
import 'package:noor/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:noor/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';
import 'package:noor/features/prayer_gate/presentation/pages/prayer_gate_overlay_page.dart';
import 'package:noor/features/qaza/presentation/bloc/qaza_bloc.dart';
import 'package:noor/features/qaza/presentation/pages/qaza_page.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:noor/features/settings/presentation/pages/profile_page.dart';
import 'package:noor/features/settings/presentation/pages/settings_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter({required PrayerGateBloc prayerGateBloc}) {
  final gateGuard = PrayerGateGuard(prayerGateBloc);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(prayerGateBloc.stream),
    redirect: (context, state) => gateGuard.redirect(state),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/prayer-gate',
        builder: (context, state) {
          final next = state.uri.queryParameters['next'] ?? '/dashboard';
          return BlocProvider.value(
            value: prayerGateBloc,
            child: PrayerGateOverlayPage(
              nextRoute: Uri.decodeComponent(next),
            ),
          );
        },
      ),
      GoRoute(
        path: '/auth/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/auth/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/auth/sign-up',
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<OnboardingBloc>(),
          child: const OnboardingPage(),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<SettingsBloc>()..add(LoadSettings()),
          child: const ProfilePage(),
        ),
      ),
      GoRoute(
        path: '/settings/adhan',
        builder: (context, state) => const AdhanSettingsPage(),
      ),
      GoRoute(
        path: '/adhan-alarm',
        builder: (context, state) {
          final pref = state.extra as AdhanPreference;
          return AdhanAlarmScreen(preference: pref);
        },
      ),
      ShellRoute(
        builder: (context, state, child) => NavigationScaffold(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider(
                create: (context) {
                  final bloc = getIt<DashboardBloc>()..add(LoadDashboard());
                  final handler = getIt<NotificationActionHandler>();
                  if (handler.pendingRoute != null ||
                      handler.pendingPrayer != null) {
                    handler.consumePendingForDashboard(bloc);
                  }
                  return bloc;
                },
                child: const DashboardPage(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeInOut,
                      ).animate(animation),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          ),
          GoRoute(
            path: '/qaza',
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider(
                create: (context) => getIt<QazaBloc>()..add(LoadQazaQueue()),
                child: const QazaPage(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeInOut,
                      ).animate(animation),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider(
                create: (context) => getIt<SettingsBloc>()..add(LoadSettings()),
                child: const SettingsPage(),
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: CurveTween(
                        curve: Curves.easeInOut,
                      ).animate(animation),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          ),
        ],
      ),
    ],
  );
}
