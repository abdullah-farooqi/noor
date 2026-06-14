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
  });

  final DateTime visibleMonth;
  final Map<int, QazaCalendarDaySummary> summaries;
  final int? selectedEpochDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<int> onDaySelected;

  int _epochDay(DateTime date) =>
      DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  @override
  Widget build(BuildContext context) {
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
              onPressed: () => onMonthChanged(
                DateTime(visibleMonth.year, visibleMonth.month - 1),
              ),
              icon: const Icon(Icons.chevron_left, color: AppColors.primary),
            ),
            Text(
              monthLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            IconButton(
              onPressed: () => onMonthChanged(
                DateTime(visibleMonth.year, visibleMonth.month + 1),
              ),
              icon: const Icon(Icons.chevron_right, color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.tight),
        Row(
          children: const [
            Expanded(child: Center(child: Text('S', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('M', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('T', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('W', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('T', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('F', style: _weekdayStyle))),
            Expanded(child: Center(child: Text('S', style: _weekdayStyle))),
          ],
        ),
        const SizedBox(height: AppSpacing.tight),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leadingEmpty + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemBuilder: (context, index) {
            if (index < leadingEmpty) return const SizedBox.shrink();

            final day = index - leadingEmpty + 1;
            final date = DateTime(visibleMonth.year, visibleMonth.month, day);
            final epochDay = _epochDay(date);
            final summary = summaries[epochDay];
            final isSelected = selectedEpochDay == epochDay;
            final isToday = _epochDay(DateTime.now()) == epochDay;

            return InkWell(
              onTap: summary?.hasActivity == true
                  ? () => onDaySelected(epochDay)
                  : null,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isToday
                        ? AppColors.primary
                        : AppColors.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (summary != null && summary.hasActivity)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: _dotColor(summary.kind),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.standard),
        Wrap(
          spacing: AppSpacing.standard,
          runSpacing: AppSpacing.tight,
          children: const [
            _LegendDot(color: Color(0xFFD4A373), label: 'Pending'),
            _LegendDot(color: AppColors.secondary, label: 'Assigned'),
            _LegendDot(color: AppColors.primary, label: 'Completed'),
          ],
        ),
      ],
    );
  }

  Color _dotColor(QazaCalendarDayKind kind) {
    return switch (kind) {
      QazaCalendarDayKind.pending => const Color(0xFFD4A373),
      QazaCalendarDayKind.assigned => AppColors.secondary,
      QazaCalendarDayKind.completed => AppColors.primary,
      QazaCalendarDayKind.mixed => AppColors.primary,
      QazaCalendarDayKind.none => AppColors.outline,
    };
  }
}

const _weekdayStyle = TextStyle(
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
        Text(label, style: const TextStyle(color: AppColors.missedState, fontSize: 12)),
      ],
    );
  }
}
