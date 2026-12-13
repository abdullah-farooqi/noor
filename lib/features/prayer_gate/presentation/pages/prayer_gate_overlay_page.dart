import 'dart:async';

import 'package:flutter/material.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/prayer_gate/presentation/bloc/prayer_gate_bloc.dart';

class PrayerGateOverlayPage extends StatefulWidget {
  const PrayerGateOverlayPage({super.key, required this.nextRoute});

  final String nextRoute;

  @override
  State<PrayerGateOverlayPage> createState() => _PrayerGateOverlayPageState();
}

class _PrayerGateOverlayPageState extends State<PrayerGateOverlayPage> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining();
    });
    _updateRemaining();
  }

  void _updateRemaining() {
    final end = context.read<PrayerGateBloc>().state.gateState.windowEnd;
    if (end == null || !mounted) return;
    setState(() {
      final diff = end.difference(DateTime.now());
      _remaining = diff.isNegative ? Duration.zero : diff;
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrayerGateBloc, PrayerGateState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null && state.isGateActive) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save. Please try again.')),
          );
          return;
        }
        // Inactive too: the window can close while this screen is open.
        if (state.status == PrayerGateStatus.logged ||
            state.status == PrayerGateStatus.bypassed ||
            state.status == PrayerGateStatus.inactive) {
          context.read<PrayerGateBloc>().add(PrayerGateResetNavigation());
          context.go(widget.nextRoute);
        }
      },
      builder: (context, state) {
        final prayer = state.gateState.prayerName;
        if (prayer == null || !state.isGateActive) {
          return Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenEdge),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildQamarGlow(),
                    const SizedBox(height: AppSpacing.section),
                    Text(
                      prayer.arabicNameOn(
                        DateTime.now(),
                        attends: state.attendsJumuah,
                      ),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontFamily: AppTheme.arabicFontFamily,
                            color: AppColors.secondary,
                            fontSize: 42,
                          ),
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: AppSpacing.tight),
                    Text(
                      '${prayer.nameOn(DateTime.now(), attends: state.attendsJumuah)} time',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.missedState,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.tight),
                    Text(
                      _formatRemaining(_remaining),
                      style: TextStyle(color: AppColors.primary, fontSize: 13),
                    ),
                    const SizedBox(height: AppSpacing.major),
                    Text(
                      '"The most beloved of deeds to Allah is that which is consistent, even if it is small."',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.major),
                    ElevatedButton(
                      onPressed: () {
                        HapticsHelper.mediumImpact();
                        context.read<PrayerGateBloc>().add(
                          PrayerGatePrayedTapped(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: const Text('I prayed'),
                    ),
                    const SizedBox(height: AppSpacing.tight),
                    OutlinedButton(
                      onPressed: () {
                        HapticsHelper.lightImpact();
                        context.read<PrayerGateBloc>().add(
                          PrayerGateQazaTapped(),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: const Text('Log as Qaza'),
                    ),
                    const SizedBox(height: AppSpacing.tight),
                    TextButton(
                      onPressed: () {
                        HapticsHelper.lightImpact();
                        context.read<PrayerGateBloc>().add(
                          PrayerGateMissedTapped(),
                        );
                      },
                      child: Text(
                        'I missed this prayer',
                        style: TextStyle(color: AppColors.missedState),
                      ),
                    ),
                    if (state.gateState.graceBypassAvailable) ...[
                      const SizedBox(height: AppSpacing.standard),
                      TextButton(
                        onPressed: () {
                          HapticsHelper.lightImpact();
                          context.read<PrayerGateBloc>().add(
                            PrayerGateGraceBypassTapped(),
                          );
                        },
                        child: Text(
                          "I'll log this later  ›",
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                      Text(
                        'You have until tomorrow to log this prayer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.missedState,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQamarGlow() =>
      const QamarWidget(state: QamarState.attentive, size: 140);

  String _formatRemaining(Duration remaining) {
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    final seconds = remaining.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    if (hours > 0) return '${hours}h ${minutes}m remaining';
    return '${minutes}m ${seconds}s remaining';
  }
}
