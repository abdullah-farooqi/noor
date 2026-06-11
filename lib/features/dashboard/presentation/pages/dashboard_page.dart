import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:noor/core/theme/animation_extensions.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return '00:00:00';
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state.status == DashboardStatus.loading ||
            state.status == DashboardStatus.initial) {
          return const Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final now = DateTime.now();
        final formattedDate = DateFormat('EEEE, MMMM d').format(now);

        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<DashboardBloc>().add(LoadDashboard());
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenEdge,
                  vertical: AppSpacing.standard,
                ),
                children: [
                  // Header Area
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formattedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.missedState),
                            ),
                            Text(
                              state.settings?.name != null
                                  ? 'Assalamu Alaikum, ${state.settings!.name}'
                                  : 'Assalamu Alaikum',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.tight),
                      IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: AppColors.primary,
                        ),
                        onPressed: () {
                          HapticsHelper.lightImpact();
                          context.read<DashboardBloc>().add(LoadDashboard());
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  // Banners Staggered
                  if (state.showBatteryBanner) ...[
                    _buildBatteryBanner(context),
                    const SizedBox(height: AppSpacing.tight),
                  ],
                  if (state.showExactAlarmBanner) ...[
                    _buildExactAlarmBanner(context),
                    const SizedBox(height: AppSpacing.tight),
                  ],
                  if (state.showResetBanner) ...[
                    _buildResetBanner(context),
                    const SizedBox(height: AppSpacing.tight),
                  ],
                  if (state.showCorrectionBanner &&
                      state.correctionPrayer != null) ...[
                    _buildCorrectionBanner(context, state.correctionPrayer!),
                    const SizedBox(height: AppSpacing.tight),
                  ],

                  // Next Prayer Hero Card (Breathing animation)
                  BreathingCard(child: _buildHeroCard(context, state)),
                  const SizedBox(height: AppSpacing.standard),

                  // Weekly Summary Card
                  _buildWeeklySummaryCard(context, state),
                  const SizedBox(height: AppSpacing.standard),

                  if (state.dailyPlan != null &&
                      state.dailyPlan!.qazaItems.isNotEmpty) ...[
                    _buildRecoveryPlanCard(context, state),
                    const SizedBox(height: AppSpacing.standard),
                  ],

                  // Today's Prayers Section Header
                  Text(
                    "Today's Prayers",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.tight),

                  // Today's Prayers List
                  ...List.generate(state.todayPrayers.length, (index) {
                    final prayer = state.todayPrayers[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.tight),
                      child: _buildPrayerCard(context, prayer, state),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBatteryBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.battery_alert, color: AppColors.primary),
          const SizedBox(width: AppSpacing.tight),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Battery Optimization',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Disable optimization for Nūr to ensure accurate notification alerts.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.tight),
          TextButton(
            onPressed: () {
              HapticsHelper.lightImpact();
              context.read<DashboardBloc>().add(DismissBatteryBannerEvent());
            },
            child: const Text(
              'Dismiss',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExactAlarmBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.tertiary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.alarm_on_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.tight),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder Reliability',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Allow exact alarms so prayer reminders arrive on time.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.tight),
          TextButton(
            onPressed: () {
              HapticsHelper.lightImpact();
              context.read<DashboardBloc>().add(
                RequestExactAlarmPermissionEvent(),
              );
            },
            child: const Text(
              'Allow',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.restart_alt, color: AppColors.primary),
          const SizedBox(width: AppSpacing.tight),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sunday Reset',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Would you like to reset your weekly tracking statistics for a fresh start?',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.tight),
          TextButton(
            onPressed: () {
              HapticsHelper.mediumImpact();
              context.read<DashboardBloc>().add(ResetWeeklyStatsEvent());
            },
            child: const Text(
              'Reset',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrectionBanner(BuildContext context, PrayerEntry entry) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.error),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  'Your recent ${entry.prayerName.displayName} was marked missed. Did you pray it?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.tight,
            children: [
              TextButton(
                onPressed: () {
                  HapticsHelper.lightImpact();
                  context.read<DashboardBloc>().add(ConfirmCorrectionEvent());
                },
                child: const Text(
                  'Yes, missed',
                  style: TextStyle(color: AppColors.missedState),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  HapticsHelper.mediumImpact();
                  context.read<DashboardBloc>().add(RejectCorrectionEvent());
                },
                child: const Text('I prayed it'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, DashboardState state) {
    final hasNext = state.nextPrayer != null;
    final nextName = hasNext ? state.nextPrayer!.displayName : 'Fajr';
    final arabicName = hasNext ? state.nextPrayer!.arabicName : 'الفجر';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.major),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT PRAYER',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: AppColors.onPrimary.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Rubik',
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text(
                  arabicName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 36,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.standard),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatDuration(state.countdown),
              style: const TextStyle(
                fontFamily: 'Rubik',
                fontSize: 48,
                fontWeight: FontWeight.w300,
                color: AppColors.onPrimary,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: AppColors.onPrimary.withValues(alpha: 0.6),
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  state.settings?.city ?? "Local",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.onPrimary.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryCard(BuildContext context, DashboardState state) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.standard),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  state.weeklyProgress,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.missedState,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryPlanCard(BuildContext context, DashboardState state) {
    final plan = state.dailyPlan!;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Recovery",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${plan.completedItems}/${plan.totalItems} planned prayers complete',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.missedState,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          ...plan.qazaItems.map(
            (item) => _buildRecoveryPlanItem(context, item),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryPlanItem(BuildContext context, QazaItem item) {
    final isCompleted = item.status == QazaStatus.completed;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.micro),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isCompleted || item.id == null
            ? null
            : () {
                HapticsHelper.mediumImpact();
                context.read<DashboardBloc>().add(
                  CompleteAssignedQazaEvent(item.id!),
                );
              },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.tight,
            vertical: AppSpacing.tight,
          ),
          decoration: BoxDecoration(
            color: isCompleted
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? AppColors.primary : AppColors.outline,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  '${item.prayerName.displayName} Qaza',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                item.prayerName.arabicName,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  color: AppColors.missedState,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerCard(
    BuildContext context,
    PrayerEntry prayer,
    DashboardState state,
  ) {
    final isLogged = prayer.status == PrayerStatus.prayedOnTime;
    final isMissed = prayer.status == PrayerStatus.missed;
    final isQaza = prayer.status == PrayerStatus.qaza;

    Color cardColor = AppColors.surfaceVariant;
    Color textColor = AppColors.onSecondary;
    Color borderCol = AppColors.outline.withValues(alpha: 0.1);

    if (isLogged) {
      cardColor = AppColors.primary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
      borderCol = AppColors.primary.withValues(alpha: 0.3);
    } else if (isMissed) {
      cardColor = AppColors.error.withValues(alpha: 0.05);
      textColor = AppColors.error;
      borderCol = AppColors.error.withValues(alpha: 0.2);
    } else if (isQaza) {
      cardColor = AppColors.secondary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
      borderCol = AppColors.secondary.withValues(alpha: 0.3);
    }

    return GestureDetector(
      onTap: () {
        HapticsHelper.selectionClick();
        // Toggle: if not logged -> prayed. if prayed -> not logged.
        final nextStatus = isLogged
            ? PrayerStatus.notLogged
            : PrayerStatus.prayedOnTime;
        context.read<DashboardBloc>().add(
          LogPrayerEvent(prayerName: prayer.prayerName, status: nextStatus),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.standard),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderCol, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayer.prayerName.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Rubik',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    prayer.status.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: isLogged
                          ? AppColors.primary
                          : (isMissed
                                ? AppColors.error
                                : AppColors.missedState),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.tight),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  prayer.prayerName.arabicName,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 22,
                    color: textColor.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(width: AppSpacing.standard),
                if (isLogged)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 24,
                  )
                else if (isMissed)
                  const Icon(Icons.cancel, color: AppColors.error, size: 24)
                else if (isQaza)
                  const Icon(Icons.stars, color: AppColors.secondary, size: 24)
                else
                  const Icon(
                    Icons.radio_button_unchecked,
                    color: AppColors.outline,
                    size: 24,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
