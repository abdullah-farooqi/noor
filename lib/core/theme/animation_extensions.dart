import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'app_theme.dart';

extension AnimationExtensions on Widget {
  /// Simple check for reduced motion to skip animations.
  bool shouldAnimate(BuildContext context) {
    return !MediaQuery.of(context).disableAnimations;
  }

  /// Scale bounce feedback when a prayer is logged.
  Widget withWarmRipple(BuildContext context) {
    if (!shouldAnimate(context)) return this;
    return animate()
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.04, 1.04),
          duration: 100.ms,
          curve: Curves.easeOut,
        )
        .then()
        .scale(
          begin: const Offset(1.04, 1.04),
          end: const Offset(1.0, 1.0),
          duration: 120.ms,
          curve: Curves.elasticOut,
        );
  }

  /// Qaza completed make-up credit animation.
  Widget withQazaCompletedFeedback(BuildContext context) {
    if (!shouldAnimate(context)) return this;
    return animate()
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.04, 1.04),
          duration: 120.ms,
        )
        .then()
        .scale(
          end: const Offset(1.0, 1.0),
          duration: 180.ms,
          curve: Curves.elasticOut,
        );
  }

  /// Staggered fade and slide animation.
  Widget withStagger(BuildContext context, int index) {
    if (!shouldAnimate(context)) return this;
    return animate()
        .fadeIn(duration: 300.ms, delay: (index * 50).ms)
        .slideY(
          begin: 0.1,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOut,
          delay: (index * 50).ms,
        );
  }
}

/// Breathing glow idle card (pulses glow shadow over 4s cycle).
class BreathingCard extends StatefulWidget {
  final Widget child;

  const BreathingCard({super.key, required this.child});

  @override
  State<BreathingCard> createState() => _BreathingCardState();
}

class _BreathingCardState extends State<BreathingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _pulse,
      child: widget.child,
      builder: (context, child) {
        final value = _pulse.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04 + value * 0.08),
                blurRadius: 16 + value * 8,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// Scale pulse widget for prayer selection.
class PrayerCardPulse extends StatelessWidget {
  final bool selected;
  final Widget child;

  const PrayerCardPulse({
    super.key,
    required this.selected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      return child;
    }

    return AnimatedScale(
      scale: selected ? 1.02 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: child,
    );
  }
}

/// Graceful collapse/expand widget for removing items.
class GracefulCollapse extends StatelessWidget {
  final Widget child;
  final bool visible;

  const GracefulCollapse({
    super.key,
    required this.child,
    required this.visible,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: visible
          ? (reduceMotion ? child : child.animate().fadeIn(duration: 250.ms))
          : const SizedBox.shrink(),
    );
  }
}
