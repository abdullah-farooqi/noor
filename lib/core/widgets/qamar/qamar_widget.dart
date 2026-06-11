import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';

/// Qamar — The Moon Mascot Widget.
///
/// Flutter-native implementation using CustomPainter + flutter_animate.
/// Fully replicates the visual identity described in Mascot Design Doc §2–§5.
///
/// When the official Rive `.riv` file is available (Sprint 4), replace the
/// [_QamarPainter] render with `Rive(artboard: _artboard)` — all state-driving
/// code in QamarController and DashboardBloc remains unchanged.
class QamarWidget extends StatefulWidget {
  final QamarState state;
  final double size;
  final String? copyLine;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showCopy;

  const QamarWidget({
    super.key,
    required this.state,
    this.size = 120,
    this.copyLine,
    this.onTap,
    this.onLongPress,
    this.showCopy = true,
  });

  @override
  State<QamarWidget> createState() => _QamarWidgetState();
}

class _QamarWidgetState extends State<QamarWidget>
    with TickerProviderStateMixin {
  late AnimationController _idleController;
  late AnimationController _glowController;
  late AnimationController _burstController;
  late AnimationController _copyFadeController;

  bool _copyVisible = false;

  @override
  void initState() {
    super.initState();

    // Idle breathing — 8s loop, barely perceptible scale
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    // Glow pulse — varies by state
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Burst animation — for celebrate/action states
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Copy line fade
    _copyFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _showCopyIfNeeded();
  }

  @override
  void didUpdateWidget(QamarWidget old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _onStateChanged(old.state, widget.state);
    }
    if (old.copyLine != widget.copyLine &&
        widget.copyLine != null &&
        widget.copyLine!.isNotEmpty) {
      _flashCopy();
    }
  }

  void _onStateChanged(QamarState _, QamarState to) {
    // Adjust glow speed per state
    _glowController.duration = _glowDuration(to);
    _glowController
      ..stop()
      ..repeat(reverse: true);

    // Fire burst for transient action states
    if (to == QamarState.celebrating ||
        to == QamarState.warmApproval ||
        to == QamarState.freshStart) {
      _burstController.forward(from: 0);
    }

    _showCopyIfNeeded();
  }

  Duration _glowDuration(QamarState state) {
    return switch (state) {
      QamarState.attentive => const Duration(seconds: 4), // faster pulse
      QamarState.serene => const Duration(seconds: 8), // slow embers
      QamarState.idle => const Duration(seconds: 6),
      QamarState.night => const Duration(seconds: 5),
      _ => const Duration(seconds: 6),
    };
  }

  void _showCopyIfNeeded() {
    final copy = widget.copyLine ?? '';
    if (!widget.showCopy || copy.isEmpty) {
      setState(() => _copyVisible = false);
      return;
    }
    _flashCopy();
  }

  void _flashCopy() {
    setState(() => _copyVisible = true);
    _copyFadeController.forward(from: 0);
    // Auto-hide after 3 seconds per Mascot Design Doc §8.2
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _copyFadeController.reverse();
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() => _copyVisible = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _idleController.dispose();
    _glowController.dispose();
    _burstController.dispose();
    _copyFadeController.dispose();
    super.dispose();
  }

  /// Moon color for the current state.
  Color _moonColor(QamarState state) {
    return switch (state) {
      QamarState.idle => AppColors.qamarSilver,
      QamarState.attentive => AppColors.qamarGold,
      QamarState.celebrating => AppColors.qamarBrightGold,
      QamarState.warmApproval => AppColors.qamarGold,
      QamarState.compassionate => AppColors.qamarSilver,
      QamarState.serene => AppColors.qamarDeepGold,
      QamarState.fajrDawn => AppColors.qamarBlueWhite,
      QamarState.daytime => const Color(0xFFECEAE3),
      QamarState.night => AppColors.qamarGold,
      QamarState.freshStart => AppColors.qamarFreshWhite,
      QamarState.patient => AppColors.qamarMutedSilver,
      QamarState.welcome => AppColors.qamarBrightGold,
    };
  }

  /// Glow color per state.
  Color _glowColor(QamarState state) {
    return switch (state) {
      QamarState.celebrating ||
      QamarState.warmApproval => AppColors.qamarBrightGold,
      QamarState.serene || QamarState.night => AppColors.qamarDeepGold,
      QamarState.fajrDawn => AppColors.qamarBlueWhite,
      QamarState.freshStart => Colors.white,
      QamarState.patient => Colors.transparent,
      _ => AppColors.qamarGold,
    };
  }

  void _handleTap() {
    HapticsHelper.selectionClick();
    widget.onTap?.call();
    // Trigger tap copy flash
    _flashCopy();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _handleTap,
          onLongPress: widget.onLongPress,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _idleController,
              _glowController,
              _burstController,
            ]),
            builder: (context, child) {
              final idle = _idleController.value;
              final glow = _glowController.value;
              final burst = _burstController.value;

              // Idle breathing: scale 1.0 → 1.01 → 1.0 (barely perceptible)
              final breatheScale = reduceMotion ? 1.0 : 1.0 + (idle * 0.01);

              // Burst scale: 1.0 → 1.08 → 1.0 (celebrate easing)
              final burstScale = reduceMotion
                  ? 1.0
                  : burst < 0.5
                  ? 1.0 + (burst * 2 * 0.08)
                  : 1.08 - ((burst - 0.5) * 2 * 0.08);

              // Glow elevation: state-specific range
              final glowOpacity = _glowOpacity(widget.state, glow);
              final glowRadius = _glowRadius(widget.state, glow);

              // Animate color on state transition
              final color = _moonColor(widget.state);

              return Transform.scale(
                scale: breatheScale * burstScale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: reduceMotion
                        ? []
                        : [
                            BoxShadow(
                              color: _glowColor(
                                widget.state,
                              ).withValues(alpha: glowOpacity),
                              blurRadius: glowRadius,
                              spreadRadius: widget.state == QamarState.patient
                                  ? 0
                                  : 2,
                            ),
                          ],
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                    child: CustomPaint(
                      painter: _QamarFacePainter(
                        state: widget.state,
                        animValue: reduceMotion ? 0.0 : idle,
                        burstValue: reduceMotion ? 0.0 : burst,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Copy line — 12dp gap, auto-fades after 3s
        if (widget.showCopy &&
            _copyVisible &&
            (widget.copyLine?.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FadeTransition(
              opacity: _copyFadeController,
              child: Text(
                widget.copyLine!,
                style: const TextStyle(
                  fontFamily: 'Rubik',
                  fontSize: 14,
                  color: AppColors.qamarCopyText,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );
  }

  double _glowOpacity(QamarState state, double animValue) {
    return switch (state) {
      QamarState.patient => 0.0, // no glow
      QamarState.serene => 0.18 + animValue * 0.12, // embers
      QamarState.celebrating => 0.35 + animValue * 0.15, // burst
      QamarState.attentive => 0.20 + animValue * 0.15, // gold pulse
      QamarState.fajrDawn => 0.15 + animValue * 0.10, // soft blue
      _ => 0.12 + animValue * 0.08,
    };
  }

  double _glowRadius(QamarState state, double animValue) {
    return switch (state) {
      QamarState.celebrating => 20 + animValue * 10,
      QamarState.serene => 16 + animValue * 8,
      QamarState.attentive => 14 + animValue * 8,
      QamarState.patient => 0,
      _ => 10 + animValue * 6,
    };
  }
}

/// Draws Qamar's minimal face (2 eyes + mouth) with state-driven expressions.
/// Uses at most 5 elements per the Mascot Design Doc §2.3.
class _QamarFacePainter extends CustomPainter {
  final QamarState state;
  final double animValue; // 0.0–1.0 idle loop
  final double burstValue; // 0.0–1.0 burst

  const _QamarFacePainter({
    required this.state,
    required this.animValue,
    required this.burstValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Eye positions — relative to center
    final eyeY = cy - r * 0.12;
    final eyeSpacing = r * 0.30;
    final leftEyeX = cx - eyeSpacing;
    final rightEyeX = cx + eyeSpacing;

    // Eye size — varies by state
    final eyeW = r * 0.18;
    final eyeH = _eyeHeight(r);

    final eyePaint = Paint()
      ..color = _eyeColor()
      ..style = PaintingStyle.fill;

    // Idle wander: slight horizontal drift per animValue
    final eyeDrift = (state == QamarState.idle || state == QamarState.patient)
        ? math.sin(animValue * math.pi * 2) * r * 0.04
        : 0.0;

    // Draw eyes as rounded rectangles (almond shape)
    _drawAlmondEye(
      canvas,
      Offset(leftEyeX + eyeDrift, eyeY),
      eyeW,
      eyeH,
      eyePaint,
    );
    _drawAlmondEye(
      canvas,
      Offset(rightEyeX + eyeDrift, eyeY),
      eyeW,
      eyeH,
      eyePaint,
    );

    // Mouth
    _drawMouth(canvas, cx, cy, r, eyePaint);

    // Sparkles for celebrate / freshStart
    if ((state == QamarState.celebrating || state == QamarState.freshStart) &&
        burstValue > 0.1) {
      _drawSparkles(canvas, cx, cy, r, burstValue);
    }
  }

  Color _eyeColor() {
    return switch (state) {
      QamarState.celebrating ||
      QamarState.warmApproval => const Color(0xFF6B4E1A),
      QamarState.fajrDawn => const Color(0xFF4A6B8A),
      QamarState.patient || QamarState.compassionate => const Color(0xFF7A7068),
      _ => const Color(0xFF5C4A2A),
    };
  }

  double _eyeHeight(double r) {
    return switch (state) {
      // Celebrating / welcome: squinting happy = shorter height (crescent shape)
      QamarState.celebrating ||
      QamarState.warmApproval ||
      QamarState.welcome => r * 0.06,
      // Serene: closed = very thin line
      QamarState.serene => r * 0.025,
      // Compassionate: slightly smaller, looking down
      QamarState.compassionate || QamarState.patient => r * 0.10,
      // Attentive: wide open
      QamarState.attentive => r * 0.18,
      _ => r * 0.14,
    };
  }

  void _drawAlmondEye(
    Canvas canvas,
    Offset center,
    double w,
    double h,
    Paint paint,
  ) {
    final rect = Rect.fromCenter(center: center, width: w, height: h);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));
    canvas.drawRRect(rrect, paint);
  }

  void _drawMouth(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    Paint eyePaint,
  ) {
    final mouthPaint = Paint()
      ..color = eyePaint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.04
      ..strokeCap = StrokeCap.round;

    final mouthY = cy + r * 0.25;
    final mouthW = r * 0.28;

    final curve = switch (state) {
      // Big open smile
      QamarState.celebrating || QamarState.welcome => r * 0.14,
      // Serene, warm: closed smile
      QamarState.serene ||
      QamarState.warmApproval ||
      QamarState.freshStart => r * 0.08,
      // Compassionate: soft neutral — not a frown
      QamarState.compassionate => r * 0.02,
      // Patient: gentle soft smile
      QamarState.patient => r * 0.04,
      // Fajr: small smile
      QamarState.fajrDawn => r * 0.05,
      _ => r * 0.06,
    };

    final path = Path()
      ..moveTo(cx - mouthW, mouthY)
      ..quadraticBezierTo(cx, mouthY + curve, cx + mouthW, mouthY);

    canvas.drawPath(path, mouthPaint);
  }

  void _drawSparkles(
    Canvas canvas,
    double cx,
    double cy,
    double r,
    double burst,
  ) {
    final sparkColor = state == QamarState.freshStart
        ? Colors.white.withValues(alpha: 0.8 * (1 - burst))
        : AppColors.qamarBrightGold.withValues(alpha: 0.7 * (1 - burst));

    final sparklePaint = Paint()
      ..color = sparkColor
      ..style = PaintingStyle.fill;

    // 4 sparkles scattered from center
    final angles = [0.0, math.pi / 2, math.pi, 3 * math.pi / 2];
    for (final angle in angles) {
      final dist = r * 0.65 * burst;
      final sx = cx + math.cos(angle) * dist;
      final sy = cy + math.sin(angle) * dist;
      canvas.drawCircle(Offset(sx, sy), r * 0.05 * (1 - burst), sparklePaint);
    }
  }

  @override
  bool shouldRepaint(_QamarFacePainter old) =>
      old.state != state ||
      (old.animValue - animValue).abs() > 0.005 ||
      (old.burstValue - burstValue).abs() > 0.005;
}
