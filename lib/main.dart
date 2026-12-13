import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:noor/core/bootstrap/app_bootstrap.dart';
import 'package:noor/core/providers/prayer_provider.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';

Future<void> main() async {
  final bootstrap = await bootstrapApp();
  runApp(
    NurApp(
      router: bootstrap.router,
      authBloc: bootstrap.authBloc,
      prayerGateBloc: bootstrap.prayerGateBloc,
    ),
  );
}

class NurApp extends StatefulWidget {
  const NurApp({
    super.key,
    required this.router,
    required this.authBloc,
    required this.prayerGateBloc,
  });

  final GoRouter router;
  final AuthBloc authBloc;
  final PrayerGateBloc prayerGateBloc;

  @override
  State<NurApp> createState() => _NurAppState();
}

class _NurAppState extends State<NurApp> with WidgetsBindingObserver {
  late final PrayerProvider _prayerProvider;

  @override
  void initState() {
    super.initState();
    _prayerProvider = PrayerProvider();
    WidgetsBinding.instance.addObserver(this);
    _followSystemTheme();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _followSystemTheme() {
    AppColors.isDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
  }

  @override
  void didChangePlatformBrightness() {
    setState(_followSystemTheme);
    // AppColors is read outside Theme.of, so every widget has to rebuild.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    context.visitChildElements(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PrayerProvider>.value(value: _prayerProvider),
        BlocProvider<AuthBloc>.value(value: widget.authBloc),
        BlocProvider<PrayerGateBloc>.value(value: widget.prayerGateBloc),
      ],
      child: MaterialApp.router(
        title: 'Nūr',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppColors.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child!,
        ),
        routerConfig: widget.router,
      ),
    );
  }
}
