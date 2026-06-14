import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:noor/core/bootstrap/app_bootstrap.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/providers/prayer_provider.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/auth/presentation/bloc/auth_event.dart';

Future<void> main() async {
  final bootstrap = await bootstrapApp();
  runApp(
    NurApp(
      router: bootstrap.router,
      prayerGateBloc: bootstrap.prayerGateBloc,
    ),
  );
}

class NurApp extends StatefulWidget {
  const NurApp({
    super.key,
    required this.router,
    required this.prayerGateBloc,
  });

  final GoRouter router;
  final PrayerGateBloc prayerGateBloc;

  @override
  State<NurApp> createState() => _NurAppState();
}

class _NurAppState extends State<NurApp> {
  late final PrayerProvider _prayerProvider;

  @override
  void initState() {
    super.initState();
    _prayerProvider = PrayerProvider();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PrayerProvider>.value(value: _prayerProvider),
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(AuthStarted()),
        ),
        BlocProvider<PrayerGateBloc>.value(value: widget.prayerGateBloc),
      ],
      child: MaterialApp.router(
        title: 'Nūr',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: widget.router,
      ),
    );
  }
}
