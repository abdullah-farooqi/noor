import 'package:flutter/material.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/platform/keep_awake.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';

/// Settings switch for [KeepAwake].
class KeepAwakeTile extends StatefulWidget {
  const KeepAwakeTile({super.key});

  @override
  State<KeepAwakeTile> createState() => _KeepAwakeTileState();
}

class _KeepAwakeTileState extends State<KeepAwakeTile> {
  bool _on = false;

  @override
  void initState() {
    super.initState();
    KeepAwake.isOn().then(_show);
  }

  void _show(bool on) {
    if (mounted) setState(() => _on = on);
  }

  Future<void> _set(bool value) async {
    final on = await KeepAwake.set(value);
    _show(on);
    if (!value || on || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Allow "Display over other apps" for Nūr, then switch this on again.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    await getIt<PrayerGatePlatform>().requestOverlayPermission();
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: const Text(
      'Keep reminders on time',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    subtitle: const Text(
      'Some phones, Infinix and Tecno among them, pause closed apps and hold '
      'back the adhan. This keeps Nūr awake and shows a quiet notification.',
    ),
    contentPadding: EdgeInsets.zero,
    value: _on,
    onChanged: _set,
  );
}
