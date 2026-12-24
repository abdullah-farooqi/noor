import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/features/notifications/presentation/pages/adhan_page.dart';
import 'package:noor/features/qibla/presentation/pages/qibla_page.dart';
import 'package:noor/core/presentation/navigation_scaffold.dart';
import 'package:noor/core/presentation/splash_page.dart';
import 'package:noor/core/router/go_router_refresh_stream.dart';
import 'package:noor/core/router/guards/prayer_gate_guard.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/auth/presentation/pages/sign_in_page.dart';
import 'package:noor/features/auth/presentation/pages/sign_up_page.dart';
import 'package:noor/features/auth/presentation/pages/welcome_page.dart';
import 'package:noor/features/calendar/presentation/pages/calendar_page.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:noor/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:noor/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:noor/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';
import 'package:noor/features/prayer_gate/presentation/pages/blocked_apps_page.dart';
import 'package:noor/features/prayer_gate/presentation/pages/prayer_gate_overlay_page.dart';
import 'package:noor/features/qaza/presentation/bloc/qaza_bloc.dart';
import 'package:noor/features/qaza/presentation/pages/qaza_page.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:noor/features/settings/presentation/pages/profile_page.dart';
import 'package:noor/features/settings/presentation/pages/settings_page.dart';
import 'package:rxdart/rxdart.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter({
  required PrayerGateBloc prayerGateBloc,
  required AuthBloc authBloc,
}) {
  final gateGuard = PrayerGateGuard(prayerGateBloc);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(
      Rx.merge([prayerGateBloc.stream, authBloc.stream]),
    ),
    redirect: (context, state) {
      final authState = authBloc.state;
      final path = state.matchedLocation;

      // --- Auth guard ---
      final isAuthRoute = path.startsWith('/auth') || path == '/';
      final isAuthenticated =
          authState is AuthAuthenticated || authState is AuthGuest;
      // Errors and "reset sent" are transient too: leave the screen alone.
      final isLoading =
          authState is AuthLoading ||
          authState is AuthInitial ||
          authState is AuthErrorState ||
          authState is AuthPasswordResetSent;

      // Before the first auth result, stay on splash. A later AuthLoading (sign
      // in, sign out) must leave the current screen where it is.
      if (authState is AuthInitial && path != '/') return '/';

      // Not authed and trying to reach a protected route → send to welcome
      if (!isAuthenticated && !isAuthRoute && !isLoading) {
        return '/auth/welcome';
      }

      // Authed but trying to reach auth routes → send to dashboard
      // We exclude '/' so the SplashPage can handle the initial startup animation/display.
      // Guests may open sign-in and sign-up to create an account.
      final leaveAuthRoute =
          authState is AuthAuthenticated ||
          (authState is AuthGuest && path == '/auth/welcome');
      if (leaveAuthRoute && isAuthRoute && path != '/') {
        final onboardingDone = authState is AuthAuthenticated
            ? authState.onboardingComplete
            : (authState as AuthGuest).onboardingComplete;
        return onboardingDone ? '/dashboard' : '/onboarding';
      }

      // --- Prayer Gate guard ---
      return gateGuard.redirect(state);
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/prayer-gate',
        builder: (context, state) {
          final next = state.uri.queryParameters['next'] ?? '/dashboard';
          return BlocProvider.value(
            value: prayerGateBloc,
            child: PrayerGateOverlayPage(nextRoute: Uri.decodeComponent(next)),
          );
        },
      ),
      GoRoute(
        path: '/adhan',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return AdhanPage(
            prayer: PrayerName.fromDb(q['prayer'] ?? 'FAJR'),
            notificationId: int.tryParse(q['id'] ?? '') ?? 0,
            sound: q['sound'] ?? '',
            jumuah: q['jumuah'] == '1',
          );
        },
      ),
      GoRoute(path: '/qibla', builder: (context, state) => const QiblaPage()),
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
        path: '/settings/blocked-apps',
        builder: (context, state) => const BlockedAppsPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => NavigationScaffold(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider(
                create: (context) =>
                    getIt<DashboardBloc>()..add(LoadDashboard()),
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
            path: '/calendar',
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              child: BlocProvider(
                create: (context) => getIt<SettingsBloc>()..add(LoadSettings()),
                child: const CalendarPage(),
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
              child: MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) =>
                        getIt<QazaBloc>()..add(LoadQazaQueue()),
                  ),
                  BlocProvider(
                    create: (context) =>
                        getIt<SettingsBloc>()..add(LoadSettings()),
                  ),
                ],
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
