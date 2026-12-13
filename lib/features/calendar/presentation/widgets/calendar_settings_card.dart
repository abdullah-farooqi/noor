import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/calendar/domain/hijri_date.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

class CalendarSettingsCard extends StatelessWidget {
  const CalendarSettingsCard({
    super.key,
    required this.settings,
    required this.onSave,
  });

  final SettingsEntity settings;
  final void Function(SettingsEntity) onSave;

  Future<void> _pickTime(BuildContext context) async {
    final parts = settings.jumuahTime?.split(':');
    final picked = await showTimePicker(
      context: context,
      helpText: "Jumu'ah time at your mosque",
      initialTime: TimeOfDay(
        hour: int.tryParse(parts?.first ?? '') ?? 13,
        minute: int.tryParse(parts?.last ?? '') ?? 0,
      ),
    );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    onSave(
      settings.copyWith(
        jumuahTime: '${two(picked.hour)}:${two(picked.minute)}',
      ),
    );
  }

  Widget _switch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool>? onChanged,
  ) => SwitchListTile(
    title: Text(title),
    subtitle: Text(subtitle),
    value: value,
    onChanged: onChanged,
    activeColor: AppColors.primary,
    contentPadding: EdgeInsets.zero,
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final notify = settings.notificationsEnabled;
    final attends = settings.jumuahEnabled;
    final adjust = settings.hijriAdjustment;
    final today = formatHijri(hijriOf(DateTime.now(), adjust: adjust));
    final time = settings.jumuahTime;

    return Card(
      color: AppColors.surfaceVariant,
      elevation: 0,
      shape: AppShapes.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.standard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Calendar and Jumu'ah",
              style: text.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Moon sighting adjustment', style: text.bodyLarge),
                      Text('Today: $today', style: text.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'One day earlier',
                  icon: const Icon(Icons.remove),
                  onPressed: adjust > -2
                      ? () => onSave(
                          settings.copyWith(hijriAdjustment: adjust - 1),
                        )
                      : null,
                ),
                Text(
                  adjust > 0 ? '+$adjust' : '$adjust',
                  style: text.titleMedium,
                ),
                IconButton(
                  tooltip: 'One day later',
                  icon: const Icon(Icons.add),
                  onPressed: adjust < 2
                      ? () => onSave(
                          settings.copyWith(hijriAdjustment: adjust + 1),
                        )
                      : null,
                ),
              ],
            ),
            _switch(
              "I attend Jumu'ah",
              "Friday's Dhuhr is shown as Jumu'ah.",
              attends,
              (on) => onSave(settings.copyWith(jumuahEnabled: on)),
            ),
            if (attends) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Jumu'ah time"),
                subtitle: Text(
                  time == null
                      ? 'Start of Dhuhr. Set your mosque\'s time.'
                      : DateFormat.jm().format(DateFormat('HH:mm').parse(time)),
                ),
                trailing: time == null
                    ? const Icon(Icons.schedule)
                    : IconButton(
                        tooltip: 'Use the start of Dhuhr',
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            onSave(settings.copyWith(clearJumuahTime: true)),
                      ),
                onTap: () => _pickTime(context),
              ),
              _switch(
                "Jumu'ah reminder",
                'One hour before, to get ready.',
                notify && settings.jumuahReminder,
                notify
                    ? (on) => onSave(settings.copyWith(jumuahReminder: on))
                    : null,
              ),
            ],
            _switch(
              'Surah al-Kahf reminder',
              'Friday at 9 in the morning.',
              notify && settings.kahfReminder,
              notify
                  ? (on) => onSave(settings.copyWith(kahfReminder: on))
                  : null,
            ),
            _switch(
              'Islamic event reminders',
              'The evening before Ramadan, Eid, Arafah and other dates.',
              notify && settings.eventReminders,
              notify
                  ? (on) => onSave(settings.copyWith(eventReminders: on))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
