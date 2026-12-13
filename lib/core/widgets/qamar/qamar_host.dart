import 'dart:async';

import 'package:flutter/material.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/widgets/qamar/qamar_interaction.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_tooltip_sheet.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';

/// Stateful wrapper: tap copy cycling, bounce, and long-press tooltip.
class QamarHost extends StatefulWidget {
  final QamarState state;
  final double size;
  final String? copyLine;
  final Color? copyColor;
  final PrayerName? activePrayer;
  final QamarTooltipData? tooltip;
  final bool showCopy;
  final bool enableTooltip;

  const QamarHost({
    super.key,
    required this.state,
    this.size = 120,
    this.copyLine,
    this.copyColor,
    this.activePrayer,
    this.tooltip,
    this.showCopy = true,
    this.enableTooltip = true,
  });

  @override
  State<QamarHost> createState() => _QamarHostState();
}

class _QamarHostState extends State<QamarHost> {
  int _tapRotation = 0;
  String? _tapFlashCopy;
  Timer? _flashTimer;

  void _handleTap() {
    QamarInteraction.performTapHaptic(widget.state);
    final flash = QamarInteraction.tapFlashCopy(
      widget.state,
      activePrayer: widget.activePrayer,
      rotationIndex: _tapRotation,
    );
    setState(() {
      _tapRotation++;
      _tapFlashCopy = flash;
    });
    _flashTimer?.cancel();
    final flashDuration = flash.runes.length <= 2
        ? const Duration(seconds: 1)
        : const Duration(seconds: 3);
    _flashTimer = Timer(flashDuration, () {
      if (mounted) setState(() => _tapFlashCopy = null);
    });
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _handleLongPress() {
    if (!widget.enableTooltip || widget.tooltip == null) return;
    QamarInteraction.performLongPressHaptic();
    showQamarTooltipSheet(context, widget.tooltip!);
  }

  @override
  void didUpdateWidget(QamarHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state &&
        widget.state != QamarState.celebrating &&
        widget.state != QamarState.warmApproval &&
        widget.state != QamarState.compassionate) {
      _tapFlashCopy = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedCopy = _tapFlashCopy ?? widget.copyLine;

    return QamarWidget(
      state: widget.state,
      size: widget.size,
      copyLine: displayedCopy,
      copyColor: widget.copyColor,
      showCopy: widget.showCopy,
      onTap: _handleTap,
      onLongPress: widget.enableTooltip ? _handleLongPress : null,
    );
  }
}
