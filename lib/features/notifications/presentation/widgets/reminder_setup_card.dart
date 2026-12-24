import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:noor/core/platform/keep_awake.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';

/// One thing the phone has to allow before prayer reminders arrive on time.
class SetupStep {
  final String title;

  /// What to do on the screen that opens.
  final String hint;
  final Future<bool> Function() isDone;
  final Future<void> Function() ask;

  const SetupStep({
    required this.title,
    required this.hint,
    required this.isDone,
    required this.ask,
  });
}

Future<List<SetupStep>> androidSetupSteps() async {
  if (!Platform.isAndroid) return const [];
  SetupStep permission(Permission value, String title, String hint) =>
      SetupStep(
        title: title,
        hint: hint,
        isDone: () => value.isGranted,
        ask: () => value.request(),
      );
  return [
    permission(Permission.notification, 'Show notifications', 'Tap Allow.'),
    permission(
      Permission.scheduleExactAlarm,
      'Ring at the exact time',
      'Switch it on, then press back.',
    ),
    permission(
      Permission.ignoreBatteryOptimizations,
      'Run in the background',
      'Tap Allow.',
    ),
    if (await KeepAwake.isNeeded())
      SetupStep(
        title: 'Stay awake',
        hint: 'Find Nūr in the list, switch it on, then press back.',
        isDone: KeepAwake.isOn,
        ask: () async {
          if (await KeepAwake.set(true)) return;
          await Permission.systemAlertWindow.request();
          await KeepAwake.set(true);
        },
      ),
  ];
}

/// A single "Set up" button that goes through every missing [SetupStep] in turn,
/// so nobody has to hunt through the phone's settings.
class ReminderSetupCard extends StatefulWidget {
  /// Adds "Not now", which hides the card until the app is next started.
  final bool dismissible;

  /// Keeps the card, with every step ticked, once there is nothing left to do.
  final bool showWhenDone;
  final Future<List<SetupStep>> Function() load;

  const ReminderSetupCard({
    super.key,
    this.dismissible = false,
    this.showWhenDone = false,
    this.load = androidSetupSteps,
  });

  @override
  State<ReminderSetupCard> createState() => _ReminderSetupCardState();
}

class _ReminderSetupCardState extends State<ReminderSetupCard> {
  static bool _dismissed = false;

  late final AppLifecycleListener _lifecycle;
  List<SetupStep> _steps = const [];
  List<bool> _done = const [];
  SetupStep? _refused;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onChanged);
    KeepAwake.changes.addListener(_onChanged);
    _onChanged();
  }

  @override
  void dispose() {
    KeepAwake.changes.removeListener(_onChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onChanged() => unawaited(_refresh());

  Future<void> _refresh() async {
    final steps = await widget.load();
    final done = [for (final step in steps) await step.isDone()];
    if (!mounted) return;
    setState(() {
      _steps = steps;
      _done = done;
      if (done.every((d) => d)) _refused = null;
    });
  }

  Future<void> _setUp() async {
    setState(() {
      _busy = true;
      _refused = null;
    });
    SetupStep? refused;
    for (final step in _steps) {
      if (await step.isDone()) continue;
      try {
        await step.ask();
      } on PlatformException {
        // Another permission request is still on screen.
      }
      if (!await step.isDone()) {
        // Stop here rather than open the next screen over a "no".
        refused = step;
        break;
      }
      await _refresh();
    }
    await _refresh();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _refused = refused;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allDone = _done.every((d) => d);
    if (_steps.isEmpty ||
        (allDone && !widget.showWhenDone) ||
        (widget.dismissible && _dismissed)) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    final body = text.bodySmall?.copyWith(color: AppColors.primary);
    final next = _done.indexOf(false);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.tight),
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            allDone ? 'Reminders are set up' : 'Get the adhan on time',
            style: text.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.micro),
              child: Row(
                children: [
                  Icon(
                    _done[i] ? Icons.check_circle : Icons.circle_outlined,
                    size: 18,
                    color: AppColors.primary,
                    semanticLabel: _done[i] ? 'Done' : 'Not done',
                  ),
                  const SizedBox(width: AppSpacing.micro),
                  Expanded(child: Text(_steps[i].title, style: body)),
                ],
              ),
            ),
          if (!allDone) ...[
            const SizedBox(height: AppSpacing.micro),
            Text(
              _refused != null
                  ? '"${_refused!.title}" is still off. If it was greyed out or '
                        'blocked, open App info, tap the three dots, choose '
                        '"Allow restricted settings", then tap Set up again.'
                  : 'One tap opens each screen in turn. Next: '
                        '${_steps[next].hint}',
              style: body,
            ),
            const SizedBox(height: AppSpacing.tight),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.tight,
              children: [
                if (widget.dismissible)
                  TextButton(
                    onPressed: () => setState(() => _dismissed = true),
                    child: const Text('Not now'),
                  ),
                if (_refused != null)
                  const TextButton(
                    onPressed: openAppSettings,
                    child: Text('App info'),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _setUp,
                  child: const Text('Set up'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
