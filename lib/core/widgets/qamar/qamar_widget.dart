import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';

/// Qamar, the moon mascot.
///
/// Drawn and animated in Flutter: entrance pop, floating and breathing, random
/// blinks and glances, and a squash-and-stretch hop with sparkles for good
/// news. All motion stops when the system asks for reduced motion.
class QamarWidget extends StatefulWidget {
  final QamarState state;
  final double size;
  final String? copyLine;
  final Color? copyColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showCopy;

  const QamarWidget({
    super.key,
    required this.state,
    this.size = 120,
    this.copyLine,
    this.copyColor,
    this.onTap,
    this.onLongPress,
    this.showCopy = true,
  });

  @override
  State<QamarWidget> createState() => _QamarWidgetState();
}

class _QamarWidgetState extends State<QamarWidget>
    with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
  );
  late final AnimationController _gaze = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  final math.Random _random = math.Random();
  Timer? _blinkTimer;
  Timer? _copyTimer;
  Offset _gazeFrom = Offset.zero;
  Offset _gazeTo = Offset.zero;
  bool _motion = false;
  bool _copyVisible = false;

  @override
  void initState() {
    super.initState();
    _showCopy();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = !MediaQuery.of(context).disableAnimations;
    if (motion == _motion && _enter.value > 0) return;
    _motion = motion;
    if (motion) {
      _clock.repeat();
      _enter.forward();
      _scheduleBlink();
    } else {
      _blinkTimer?.cancel();
      _clock.value = 0;
      _react.value = 0;
      _blink.value = 0;
      _enter.value = 1;
    }
  }

  @override
  void didUpdateWidget(QamarWidget old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state && _motion && _reacts(widget.state)) {
      _react.forward(from: 0);
    }
    if (old.copyLine != widget.copyLine) _showCopy();
  }

  static bool _reacts(QamarState state) => switch (state) {
    QamarState.celebrating ||
    QamarState.warmApproval ||
    QamarState.freshStart ||
    QamarState.welcome ||
    QamarState.attentive ||
    QamarState.compassionate => true,
    _ => false,
  };

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 1900 + _random.nextInt(2700)),
      () async {
        if (!mounted || !_motion) return;
        final blinks = _random.nextDouble() < 0.18 ? 2 : 1;
        if (_random.nextDouble() < 0.4) _glance();
        for (var i = 0; i < blinks && mounted && _motion; i++) {
          await _blink.forward(from: 0).orCancel.catchError((_) {});
          if (!mounted) return;
          await _blink.reverse().orCancel.catchError((_) {});
        }
        if (mounted && _motion) _scheduleBlink();
      },
    );
  }

  void _glance() {
    _gazeFrom = Offset.lerp(_gazeFrom, _gazeTo, _gaze.value)!;
    _gazeTo = _gazeTo == Offset.zero
        ? Offset(_random.nextDouble() * 2 - 1, _random.nextDouble() - 0.5)
        : Offset.zero;
    _gaze.forward(from: 0);
  }

  /// Shows the copy line, then hides it after three seconds.
  void _showCopy() {
    _copyTimer?.cancel();
    _copyVisible = widget.showCopy && (widget.copyLine?.isNotEmpty ?? false);
    if (!_copyVisible) return;
    _copyTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _copyVisible = false);
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _copyTimer?.cancel();
    _clock.dispose();
    _enter.dispose();
    _react.dispose();
    _blink.dispose();
    _gaze.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (_motion) _react.forward(from: 0);
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      HapticsHelper.selectionClick();
      setState(_showCopy);
    }
  }

  static Color _moonColor(QamarState state) => switch (state) {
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

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: 'Qamar, your moon companion',
          child: GestureDetector(
            onTap: _handleTap,
            onLongPress: widget.onLongPress,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: _moonColor(widget.state)),
              duration: const Duration(milliseconds: 600),
              builder: (context, color, _) => RepaintBoundary(
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _QamarPainter(this, color!),
                ),
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: Duration(milliseconds: _motion ? 350 : 0),
          child: _copyVisible
              ? Padding(
                  key: ValueKey(widget.copyLine),
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    widget.copyLine!,
                    style: TextStyle(
                      fontFamily: 'Rubik',
                      fontSize: 14,
                      color: widget.copyColor ?? AppColors.qamarCopyText,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _QamarPainter extends CustomPainter {
  _QamarPainter(this.anim, this.color)
    : state = anim.widget.state,
      super(
        repaint: Listenable.merge([
          anim._clock,
          anim._enter,
          anim._react,
          anim._blink,
          anim._gaze,
        ]),
      );

  final _QamarWidgetState anim;
  final QamarState state;
  final Color color;

  bool get _happy =>
      state == QamarState.celebrating ||
      state == QamarState.warmApproval ||
      state == QamarState.serene;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.42;
    final center = Offset(size.width / 2, size.height / 2);
    final wave = math.sin(anim._clock.value * math.pi * 4); // 4 s cycle
    final t = anim._react.value;
    final reacting = t > 0 && t < 1;

    // Hop: crouch, leap, land, settle.
    var lift = 0.0, squash = 0.0, tilt = 0.0;
    if (reacting && state != QamarState.compassionate) {
      if (t < 0.18) {
        squash = 0.14 * math.sin(t / 0.18 * math.pi / 2);
      } else if (t < 0.64) {
        final p = (t - 0.18) / 0.46;
        lift = math.sin(p * math.pi) * r * 0.55;
        squash = -0.10 * math.cos(p * math.pi / 2);
      } else {
        final p = (t - 0.64) / 0.36;
        squash = 0.13 * math.sin(p * math.pi * 2) * (1 - p);
      }
    } else if (reacting) {
      // A slow, kind head tilt instead of a hop.
      tilt = math.sin(t * math.pi) * 0.14;
    }
    if (state == QamarState.attentive) tilt += wave * 0.035;
    if (state == QamarState.serene) tilt += wave * 0.05;

    final bob = wave * r * 0.06;
    final breathe = wave * 0.015;
    final pop = Curves.elasticOut.transform(anim._enter.value);

    // Ground shadow shrinks as Qamar rises.
    final height = lift - bob;
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, r * 1.14),
        width: math.max(0, r * 1.2 - height * 0.8) * pop,
        height: r * 0.14 * pop,
      ),
      Paint()..color = AppColors.primary.withValues(alpha: 0.10),
    );

    canvas.save();
    // Squash pivots at the base so the moon sits on its shadow.
    canvas.translate(center.dx, center.dy + r + bob - lift);
    canvas.rotate(tilt);
    canvas.scale(pop * (1 + squash + breathe), pop * (1 - squash - breathe));
    canvas.translate(0, -r);
    _drawBody(canvas, r, wave);
    _drawFace(canvas, r);
    canvas.restore();

    if (reacting &&
        (state == QamarState.celebrating ||
            state == QamarState.warmApproval ||
            state == QamarState.freshStart)) {
      _drawSparkles(canvas, center, r, t);
    }
  }

  void _drawBody(Canvas canvas, double r, double wave) {
    final body = Rect.fromCircle(center: Offset.zero, radius: r);
    if (state != QamarState.patient) {
      canvas.drawCircle(
        Offset.zero,
        r * (1.06 + 0.05 * wave),
        Paint()
          ..color = color.withValues(alpha: 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.28),
      );
    }
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.1,
          colors: [
            Color.lerp(color, Colors.white, 0.55)!,
            color,
            Color.lerp(color, const Color(0xFF6B5A33), 0.22)!,
          ],
          stops: const [0, 0.6, 1],
        ).createShader(body),
    );
    // Crescent shade on the right edge, the mark that says "moon".
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(body),
      Path()
        ..addOval(body.shift(Offset(-r * 0.30, -r * 0.08)).inflate(r * 0.04)),
    );
    canvas.drawPath(
      crescent,
      Paint()..color = const Color(0xFF6B5A33).withValues(alpha: 0.16),
    );
    final crater = Paint()
      ..color = const Color(0xFF6B5A33).withValues(alpha: 0.10);
    canvas.drawCircle(Offset(-r * 0.48, -r * 0.45), r * 0.13, crater);
    canvas.drawCircle(Offset(r * 0.42, -r * 0.55), r * 0.07, crater);
    canvas.drawCircle(Offset(-r * 0.55, r * 0.48), r * 0.09, crater);
  }

  void _drawFace(Canvas canvas, double r) {
    final ink = switch (state) {
      QamarState.fajrDawn => const Color(0xFF3B5A78),
      QamarState.patient || QamarState.compassionate => const Color(0xFF6A6058),
      _ => const Color(0xFF4E3D20),
    };
    final gaze =
        Offset.lerp(anim._gazeFrom, anim._gazeTo, anim._gaze.value)! * r * 0.06;
    final open = 1 - anim._blink.value * 0.92;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.075
      ..strokeCap = StrokeCap.round;

    for (final side in const [-1.0, 1.0]) {
      final eye = Offset(side * r * 0.32, -r * 0.10) + gaze;
      if (_happy) {
        // Closed, smiling eyes.
        final dip = state == QamarState.serene ? r * 0.10 : -r * 0.14;
        canvas.drawPath(
          Path()
            ..moveTo(eye.dx - r * 0.12, eye.dy)
            ..quadraticBezierTo(
              eye.dx,
              eye.dy + dip,
              eye.dx + r * 0.12,
              eye.dy,
            ),
          line,
        );
        continue;
      }
      final tall = switch (state) {
        QamarState.attentive || QamarState.welcome => r * 0.30,
        QamarState.patient || QamarState.compassionate => r * 0.20,
        _ => r * 0.25,
      };
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: r * 0.18, height: tall * open),
        Paint()..color = ink,
      );
      if (open > 0.6) {
        canvas.drawCircle(
          eye + Offset(-r * 0.03, -tall * 0.22),
          r * 0.035,
          Paint()..color = Colors.white,
        );
      }
    }

    final blush = Paint()
      ..color = const Color(
        0xFFE08A6B,
      ).withValues(alpha: _happy || state == QamarState.welcome ? 0.45 : 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05);
    for (final side in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * r * 0.52, r * 0.14),
          width: r * 0.24,
          height: r * 0.13,
        ),
        blush,
      );
    }

    final mouth = Offset(0, r * 0.22) + gaze * 0.5;
    if (state == QamarState.celebrating || state == QamarState.welcome) {
      // Open smile.
      canvas.drawPath(
        Path()
          ..moveTo(mouth.dx - r * 0.22, mouth.dy)
          ..quadraticBezierTo(
            mouth.dx,
            mouth.dy + r * 0.42,
            mouth.dx + r * 0.22,
            mouth.dy,
          )
          ..close(),
        Paint()..color = ink,
      );
      return;
    }
    final curve = switch (state) {
      QamarState.compassionate => r * 0.07,
      QamarState.patient => r * 0.10,
      _ => r * 0.16,
    };
    canvas.drawPath(
      Path()
        ..moveTo(mouth.dx - r * 0.18, mouth.dy)
        ..quadraticBezierTo(
          mouth.dx,
          mouth.dy + curve,
          mouth.dx + r * 0.18,
          mouth.dy,
        ),
      line,
    );
  }

  void _drawSparkles(Canvas canvas, Offset center, double r, double t) {
    final out = Curves.easeOutCubic.transform(t);
    final paint = Paint()
      ..color = AppColors.qamarDeepGold.withValues(alpha: (1 - t).clamp(0, 1));
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + math.pi / 8;
      final at =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (r * (0.9 + 0.55 * out));
      final s = r * (i.isEven ? 0.13 : 0.08) * math.sin(t * math.pi);
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy - s)
          ..quadraticBezierTo(at.dx, at.dy, at.dx + s, at.dy)
          ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + s)
          ..quadraticBezierTo(at.dx, at.dy, at.dx - s, at.dy)
          ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - s),
        paint,
      );
    }
  }

  // Frames come from the repaint listenable; this covers rebuilds.
  @override
  bool shouldRepaint(_QamarPainter old) =>
      old.state != state || old.color != color;
}
