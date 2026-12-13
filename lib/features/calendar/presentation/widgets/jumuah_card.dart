import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/calendar/domain/jumuah.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class JumuahCard extends StatefulWidget {
  const JumuahCard({
    super.key,
    required this.settings,
    required this.today,
    required this.dhuhrOn,
    required this.onSunnahsChanged,
  });

  final SettingsEntity settings;
  final DateTime today;
  final Future<DateTime?> Function(DateTime) dhuhrOn;
  final ValueChanged<String> onSunnahsChanged;

  @override
  State<JumuahCard> createState() => _JumuahCardState();
}

class _JumuahCardState extends State<JumuahCard> {
  late Future<DateTime?> _dhuhr = widget.dhuhrOn(nextFriday(widget.today));

  @override
  void didUpdateWidget(JumuahCard old) {
    super.didUpdateWidget(old);
    final s = widget.settings;
    final was = old.settings;
    if (s.city != was.city ||
        s.country != was.country ||
        s.calculationMethod != was.calculationMethod ||
        old.today != widget.today) {
      _dhuhr = widget.dhuhrOn(nextFriday(widget.today));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final settings = widget.settings;
    final friday = nextFriday(widget.today);
    final isToday = friday == widget.today;
    final day = localEpochDay(friday);
    final done = sunnahsDone(settings.jumuahDone, day);
    final muted = text.bodySmall?.copyWith(color: AppColors.missedState);

    return Card(
      color: AppColors.surfaceVariant,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: AppShapes.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.standard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      "Jumu'ah",
                      style: text.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Text(
                  'الجمعة',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFontFamily,
                    fontSize: 24,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            FutureBuilder<DateTime?>(
              future: _dhuhr,
              builder: (context, snapshot) {
                final date = isToday
                    ? 'Today'
                    : DateFormat('EEEE, d MMMM').format(friday);
                final time = settings.jumuahEnabled
                    ? jumuahTimeOn(friday, settings.jumuahTime, snapshot.data)
                    : null;
                return Text(
                  time == null
                      ? date
                      : '$date at ${DateFormat.jm().format(time)}'
                            '${settings.jumuahTime == null ? ' (start of Dhuhr)' : ''}',
                  style: text.bodyMedium,
                );
              },
            ),
            const SizedBox(height: AppSpacing.tight),
            for (final (i, sunnah) in fridaySunnahs.indexed)
              CheckboxListTile(
                value: done.contains(i),
                title: Text(sunnah, style: text.bodyMedium),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: AppColors.primary,
                onChanged: isToday
                    ? (on) {
                        HapticsHelper.selectionClick();
                        widget.onSunnahsChanged(
                          encodeSunnahs(
                            day,
                            on == true ? {...done, i} : done.difference({i}),
                          ),
                        );
                      }
                    : null,
              ),
            if (!isToday)
              Text('You can tick these off on Friday.', style: muted),
            if (settings.jumuahEnabled)
              Text("If you miss Jumu'ah, pray Dhuhr.", style: muted),
          ],
        ),
      ),
    );
  }
}
