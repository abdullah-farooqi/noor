import 'package:noor/core/utils/epoch_day.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/qaza/domain/entities/qaza_calendar_day.dart';

class QazaCalendarView extends StatelessWidget {
  const QazaCalendarView({
    super.key,
    required this.visibleMonth,
    required this.summaries,
    required this.selectedEpochDay,
    required this.onMonthChanged,
    required this.onDaySelected,
    this.showColors = false,
  });

  final DateTime visibleMonth;
  final Map<int, QazaCalendarDaySummary> summaries;
  final int? selectedEpochDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<int> onDaySelected;
  final bool showColors;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final canGoNext = visibleMonth.isBefore(currentMonth);

    final monthLabel = DateFormat('MMMM yyyy').format(visibleMonth);
    final firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(firstDay.year, firstDay.month);
    final leadingEmpty = firstDay.weekday % 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => onMonthChanged(
                DateTime(visibleMonth.year, visibleMonth.month - 1),
              ),
              icon: Icon(Icons.chevron_left, color: AppColors.primary),
            ),
            Text(
              monthLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: canGoNext
                  ? () => onMonthChanged(
                      DateTime(visibleMonth.year, visibleMonth.month + 1),
                    )
                  : null,
              icon: Icon(
                Icons.chevron_right,
                color: canGoNext ? AppColors.primary : AppColors.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.tight),
        Row(
          children: [
            Expanded(
              child: Center(child: Text('S', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('M', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('T', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('W', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('T', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('F', style: _weekdayStyle)),
            ),
            Expanded(
              child: Center(child: Text('S', style: _weekdayStyle)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.tight),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leadingEmpty + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            // Taller than wide so each day is at least 48dp high on 360dp.
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            if (index < leadingEmpty) return const SizedBox.shrink();

            final day = index - leadingEmpty + 1;
            final date = DateTime(visibleMonth.year, visibleMonth.month, day);
            final epochDay = localEpochDay(date);
            final summary = summaries[epochDay];
            final isSelected = selectedEpochDay == epochDay;
            final isToday = localEpochDay(DateTime.now()) == epochDay;

            return Semantics(
              button: summary?.hasActivity == true,
              selected: isSelected,
              label:
                  DateFormat('MMMM d').format(date) +
                  (summary?.hasActivity == true
                      ? ', ${summary!.kind.name}'
                      : ''),
              excludeSemantics: true,
              onTap: summary?.hasActivity == true
                  ? () => onDaySelected(epochDay)
                  : null,
              child: InkWell(
                onTap: summary?.hasActivity == true
                    ? () => onDaySelected(epochDay)
                    : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : (showColors
                              ? _backgroundColor(summary?.kind)
                              : AppColors.surfaceVariant),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isToday
                          ? AppColors.primary
                          : isSelected
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.outline.withValues(alpha: 0.1),
                      width: isToday || isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.onSurface,
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      // The dot is how a day with qaza is found, so it shows
                      // even with streaks off.
                      if (summary != null && summary.hasActivity)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: _dotColor(summary.kind),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (showColors) ...[
          const SizedBox(height: AppSpacing.standard),
          Wrap(
            spacing: AppSpacing.standard,
            runSpacing: AppSpacing.tight,
            children: [
              _LegendDot(color: AppColors.outline, label: 'Pending'),
              _LegendDot(color: AppColors.secondary, label: 'Assigned'),
              _LegendDot(color: AppColors.primary, label: 'Completed'),
              _LegendDot(color: AppColors.tertiary, label: 'Mixed'),
            ],
          ),
        ],
      ],
    );
  }

  Color _backgroundColor(QazaCalendarDayKind? kind) {
    if (kind == null || kind == QazaCalendarDayKind.none) {
      return AppColors.surfaceVariant;
    }
    return _dotColor(kind).withValues(alpha: 0.12);
  }

  Color _dotColor(QazaCalendarDayKind kind) {
    return switch (kind) {
      QazaCalendarDayKind.pending => AppColors.outline,
      QazaCalendarDayKind.assigned => AppColors.secondary,
      QazaCalendarDayKind.completed => AppColors.primary,
      QazaCalendarDayKind.mixed => AppColors.tertiary,
      QazaCalendarDayKind.none => AppColors.outline,
    };
  }
}

final _weekdayStyle = TextStyle(
  color: AppColors.missedState,
  fontWeight: FontWeight.bold,
  fontSize: 12,
);

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: AppColors.missedState, fontSize: 12),
        ),
      ],
    );
  }
}
