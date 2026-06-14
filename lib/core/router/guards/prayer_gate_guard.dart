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
    const allowlist = ['/', '/prayer-gate', '/auth', '/onboarding', '/adhan-alarm'];
    if (allowlist.any((route) => path.startsWith(route))) {
      return null;
    }

    final encodedDestination = Uri.encodeComponent(path);
    return '/prayer-gate?next=$encodedDestination';
  }
}
