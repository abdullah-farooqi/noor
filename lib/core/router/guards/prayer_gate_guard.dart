import 'package:go_router/go_router.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';

class PrayerGateGuard {
  const PrayerGateGuard(this._bloc);

  final PrayerGateBloc _bloc;

  String? redirect(GoRouterState routerState) {
    final gateState = _bloc.state;
    if (!gateState.isGateActive) return null;
    if (gateState.status == PrayerGateStatus.bypassed) return null;

    final path = routerState.matchedLocation;

    // '/' must be an exact match (SplashPage only).
    // Using startsWith('/') would match EVERY route and defeat the guard.
    const exactAllow = {'/'};
    const prefixAllow = [
      '/prayer-gate',
      '/auth',
      '/onboarding',
      // Never hide the adhan's Stop button, or the compass needed to pray.
      '/adhan',
      '/qibla',
    ];

    if (exactAllow.contains(path)) return null;
    if (prefixAllow.any((r) => path.startsWith(r))) return null;

    final encodedDestination = Uri.encodeComponent(path);
    return '/prayer-gate?next=$encodedDestination';
  }
}
