import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/calendar/domain/hijri_date.dart';
import 'package:noor/features/calendar/domain/islamic_events.dart';
import 'package:noor/features/calendar/presentation/widgets/jumuah_card.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

/// Months the Umm al-Qura table covers, with a year of margin at each end.
const int _firstYear = 1357;
const int _lastYear = 1499;

class CalendarView extends StatefulWidget {
  const CalendarView({
    super.key,
    required this.settings,
    required this.today,
    required this.dhuhrOn,
    required this.onSunnahsChanged,
    required this.onOpenSettings,
  });

  final SettingsEntity settings;
  final DateTime today;
  final Future<DateTime?> Function(DateTime) dhuhrOn;
  final ValueChanged<String> onSunnahsChanged;
  final VoidCallback onOpenSettings;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late DateTime _selected = widget.today;
  late ({int year, int month}) _month = _monthOf(widget.today);

  int get _adjust => widget.settings.hijriAdjustment;

  ({int year, int month}) _monthOf(DateTime date) {
    final h = hijriOf(date, adjust: _adjust);
    return (year: h.year, month: h.month);
  }

  @override
  void didUpdateWidget(CalendarView old) {
    super.didUpdateWidget(old);
    if (old.settings.hijriAdjustment != _adjust) _month = _monthOf(_selected);
  }

  void _showMonth(int offset) {
    final next = addHijriMonths(_month.year, _month.month, offset);
    if (next.year < _firstYear || next.year > _lastYear) return;
    HapticsHelper.selectionClick();
    setState(() {
      _month = next;
      _selected = gregorianOf(next.year, next.month, 1, adjust: _adjust);
    });
  }

  void _select(DateTime date) {
    HapticsHelper.selectionClick();
    setState(() {
      _selected = date;
      _month = _monthOf(date);
    });
  }

  @override
  Widget build(BuildContext context) {
    final jumuah = JumuahCard(
      settings: widget.settings,
      today: widget.today,
      dhuhrOn: widget.dhuhrOn,
      onSunnahsChanged: widget.onSunnahsChanged,
    );
    final isFriday = widget.today.weekday == DateTime.friday;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenEdge,
        vertical: AppSpacing.standard,
      ),
      children: [
        if (isFriday) ...[jumuah, const SizedBox(height: AppSpacing.section)],
        _header(context),
        const SizedBox(height: AppSpacing.tight),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final speed = details.primaryVelocity ?? 0;
            if (speed.abs() > 200) _showMonth(speed < 0 ? 1 : -1);
          },
          child: _grid(context),
        ),
        const SizedBox(height: AppSpacing.tight),
        const _Legend(),
        const SizedBox(height: AppSpacing.section),
        _dayDetails(context),
        if (!isFriday) ...[const SizedBox(height: AppSpacing.section), jumuah],
        const SizedBox(height: AppSpacing.section),
        ..._upcoming(context),
        const SizedBox(height: AppSpacing.section),
        _about(context),
      ],
    );
  }

  Widget _header(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = gregorianOf(_month.year, _month.month, 1, adjust: _adjust);
    final last = DateTime(
      first.year,
      first.month,
      first.day + daysInHijriMonth(_month.year, _month.month) - 1,
    );
    final format = DateFormat('MMMM yyyy');
    final range = first.month == last.month
        ? format.format(first)
        : '${DateFormat(first.year == last.year ? 'MMM' : 'MMM yyyy').format(first)}'
              ' – ${DateFormat('MMM yyyy').format(last)}';

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              icon: Icon(Icons.chevron_left, color: AppColors.primary),
              onPressed: () => _showMonth(-1),
            ),
            Expanded(
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '${hijriMonthNames[_month.month - 1]} ${_month.year}',
                      textAlign: TextAlign.center,
                      style: text.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    hijriMonthNamesArabic[_month.month - 1],
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppTheme.arabicFontFamily,
                      fontSize: 20,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    range,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.missedState,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              icon: Icon(Icons.chevron_right, color: AppColors.primary),
              onPressed: () => _showMonth(1),
            ),
          ],
        ),
        if (_month != _monthOf(widget.today))
          TextButton(
            onPressed: () => _select(widget.today),
            child: const Text('Back to today'),
          ),
      ],
    );
  }

  Widget _grid(BuildContext context) {
    final first = gregorianOf(_month.year, _month.month, 1, adjust: _adjust);
    final length = daysInHijriMonth(_month.year, _month.month);
    final leading = first.weekday % 7; // Sunday first, like the qaza calendar
    final weeks = ((leading + length) / 7).ceil();

    // Seven cells across a phone leave little room, so cap the text scale here.
    // The selected day below repeats the date at full size.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        children: [
          Row(
            children: [
              for (final (i, name) in [
                'Sun',
                'Mon',
                'Tue',
                'Wed',
                'Thu',
                'Fri',
                'Sat',
              ].indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.micro),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == 5 ? FontWeight.bold : FontWeight.w500,
                        color: i == 5
                            ? AppColors.primary
                            : AppColors.missedState,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _cell(week * 7 + col - leading + 1, length, first),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(int day, int length, DateTime first) {
    if (day < 1 || day > length) return const SizedBox(height: 56);

    final date = DateTime(first.year, first.month, first.day + day - 1);
    final hijri = (year: _month.year, month: _month.month, day: day);
    final events = eventsOn(hijri);
    final selected = DateUtils.isSameDay(date, _selected);
    final isToday = DateUtils.isSameDay(date, widget.today);

    final noFast = events.any((e) => e.kind == EventKind.noFast);
    final fast =
        events.any((e) => e.kind == EventKind.fast) || isWhiteDay(hijri);
    final noted = events.any(
      (e) =>
          e.kind == EventKind.occasion ||
          e.kind == EventKind.ramadan ||
          e.name.startsWith('Eid'),
    );

    final ink = selected ? AppColors.onPrimary : AppColors.onSurface;
    final label = [
      DateFormat('EEEE d MMMM').format(date),
      formatHijri(hijri),
      if (isToday) 'today',
      for (final e in events) e.name,
      if (isWhiteDay(hijri)) 'white day',
    ].join(', ');

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        onTap: () => _select(date),
        child: Material(
          color: selected
              ? AppColors.primary
              : _month.month == 9
              ? AppColors.secondary.withValues(alpha: 0.14)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isToday
                ? BorderSide(color: AppColors.primary, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _select(date),
            child: SizedBox(
              height: 52,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 10,
                        color: selected
                            ? AppColors.onPrimary
                            : AppColors.missedState,
                      ),
                    ),
                    SizedBox(
                      height: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (noted) const _Mark(_MarkKind.event),
                          if (fast && !noFast) const _Mark(_MarkKind.fast),
                          if (noFast) const _Mark(_MarkKind.noFast),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayDetails(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hijri = hijriOf(_selected, adjust: _adjust);
    final events = eventsOn(hijri);
    final fasting = fastingNote(hijri, _selected.weekday);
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
            Text(
              formatHijri(hijri),
              style: text.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(_selected),
              style: muted,
            ),
            for (final e in events) ...[
              const SizedBox(height: AppSpacing.standard),
              Text(
                e.name,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(e.note, style: text.bodyMedium),
              if (e.observedBySome)
                Text('Observed by some Muslims, not all.', style: muted),
            ],
            const SizedBox(height: AppSpacing.standard),
            Text(
              fasting ??
                  (events.isEmpty
                      ? 'No special observance on this day.'
                      : 'No special fast on this day.'),
              style: text.bodyMedium?.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _upcoming(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final upcoming = upcomingEvents(widget.today, adjust: _adjust).take(8);
    return [
      Semantics(
        header: true,
        child: Text(
          'Coming up',
          style: text.titleMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      for (final (date: date, event: event) in upcoming)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(event.name),
          subtitle: Text(
            '${formatHijri(hijriOf(date, adjust: _adjust))}\n'
            '${DateFormat('EEE, d MMM yyyy').format(date)}',
          ),
          isThreeLine: true,
          trailing: Text(
            _daysAway(date),
            style: text.bodySmall?.copyWith(color: AppColors.primary),
          ),
          onTap: () => _select(date),
        ),
    ];
  }

  String _daysAway(DateTime date) {
    // Rounded from hours so a daylight saving change cannot drop a day.
    final days = (date.difference(widget.today).inHours / 24).round();
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }

  Widget _about(BuildContext context) {
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.missedState);
    final shift = _adjust == 0
        ? ''
        : ' Adjusted by ${_adjust > 0 ? '+' : ''}$_adjust day.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dates follow the Umm al-Qura calendar of Saudi Arabia and can differ '
          'from your local moon sighting. An Islamic day begins at sunset on '
          'the evening before.$shift',
          style: muted,
        ),
        TextButton(
          onPressed: widget.onOpenSettings,
          child: const Text('Adjust dates'),
        ),
      ],
    );
  }
}

enum _MarkKind { event, fast, noFast }

/// Shapes differ as well as colors: dot, ring and bar.
class _Mark extends StatelessWidget {
  const _Mark(this.kind);

  final _MarkKind kind;

  @override
  Widget build(BuildContext context) {
    // Sits on the selected (primary) fill too, hence the surface-colored edge.
    return Container(
      width: kind == _MarkKind.noFast ? 10 : 7,
      height: kind == _MarkKind.noFast ? 4 : 7,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        shape: kind == _MarkKind.noFast ? BoxShape.rectangle : BoxShape.circle,
        color: switch (kind) {
          _MarkKind.event => AppColors.celebration,
          _MarkKind.fast => AppColors.surface,
          _MarkKind.noFast => AppColors.error,
        },
        border: kind == _MarkKind.fast
            ? Border.all(color: AppColors.prayedState, width: 2)
            : null,
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.missedState);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.standard,
      children: [
        for (final (kind, label) in const [
          (_MarkKind.event, 'Occasion'),
          (_MarkKind.fast, 'Recommended fast'),
          (_MarkKind.noFast, 'No fasting'),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Mark(kind),
              const SizedBox(width: AppSpacing.micro),
              Text(label, style: style),
            ],
          ),
      ],
    );
  }
}
