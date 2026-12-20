import 'package:noor/core/utils/epoch_day.dart';
import 'package:noor/features/calendar/domain/hijri_date.dart';
import 'package:noor/core/widgets/load_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/widgets/qamar/qamar_controller.dart';
import 'package:noor/core/widgets/qamar/qamar_host.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_tooltip_sheet.dart';
import 'package:noor/core/theme/animation_extensions.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/user_profile_helper.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/dashboard/domain/entities/prayer_entry.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/dashboard/presentation/bloc/dashboard_bloc.dart';

bool _dashboardStaticChanged(DashboardState previous, DashboardState current) {
  return previous.status != current.status ||
      previous.todayPrayers != current.todayPrayers ||
      previous.todayTimes != current.todayTimes ||
      previous.activePrayer != current.activePrayer ||
      previous.weeklyProgress != current.weeklyProgress ||
      previous.dailyPlan != current.dailyPlan ||
      previous.showResetBanner != current.showResetBanner ||
      previous.showCorrectionBanner != current.showCorrectionBanner ||
      previous.correctionPrayer != current.correctionPrayer ||
      previous.showBatteryBanner != current.showBatteryBanner ||
      previous.showExactAlarmBanner != current.showExactAlarmBanner ||
      previous.settings != current.settings ||
      previous.streak != current.streak ||
      previous.errorMessage != current.errorMessage;
}

class _OnResume extends StatefulWidget {
  const _OnResume({required this.onResume, required this.child});

  final VoidCallback onResume;
  final Widget child;

  @override
  State<_OnResume> createState() => _OnResumeState();
}

class _OnResumeState extends State<_OnResume> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: () => widget.onResume());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnResume(
      onResume: () => context.read<DashboardBloc>().add(RefreshDashboard()),
      child: BlocConsumer<DashboardBloc, DashboardState>(
        listenWhen: (p, c) =>
            p.errorMessage != c.errorMessage && c.errorMessage != null,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        buildWhen: _dashboardStaticChanged,
        builder: (context, state) {
          if (state.status == DashboardStatus.loading ||
              state.status == DashboardStatus.initial) {
            return Scaffold(
              backgroundColor: AppColors.surface,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          if (state.status == DashboardStatus.failure &&
              state.todayTimes == null) {
            return Scaffold(
              backgroundColor: AppColors.surface,
              body: LoadFailure(
                message:
                    'Could not load today\'s prayer times. Check your connection '
                    'and your city in Settings.',
                onRetry: () =>
                    context.read<DashboardBloc>().add(LoadDashboard()),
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
                                formatHijri(
                                  hijriOf(
                                    now,
                                    adjust:
                                        state.settings?.hijriAdjustment ?? 0,
                                  ),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.tight),
                        IconButton(
                          tooltip: 'Qibla direction',
                          icon: Icon(
                            Icons.explore_outlined,
                            color: AppColors.primary,
                          ),
                          onPressed: () => context.push('/qibla'),
                        ),
                        IconButton(
                          tooltip: 'Refresh',
                          icon: Icon(Icons.refresh, color: AppColors.primary),
                          onPressed: () {
                            HapticsHelper.lightImpact();
                            context.read<DashboardBloc>().add(LoadDashboard());
                          },
                        ),
                      ],
                    ),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, authState) {
                        final settings = state.settings;
                        final greetingName = settings == null
                            ? null
                            : UserProfileHelper.displayName(
                                settings,
                                authState,
                              );
                        return Text(
                          greetingName != null &&
                                  greetingName != 'Your Profile' &&
                                  greetingName != 'Guest'
                              ? 'Assalamu Alaikum, $greetingName'
                              : 'Assalamu Alaikum',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        );
                      },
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

                    const Center(child: _DashboardMascot()),
                    const SizedBox(height: AppSpacing.tight),

                    const BreathingCard(child: _DashboardHeroCard()),
                    const SizedBox(height: AppSpacing.standard),

                    if ((state.settings?.streaksVisible ?? false) &&
                        state.streak != null) ...[
                      _buildStreakCard(context, state.streak!),
                      const SizedBox(height: AppSpacing.standard),
                    ],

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
                      state.todayPrayers.isNotEmpty &&
                              state.todayPrayers.first.date <
                                  localEpochDay(DateTime.now())
                          ? "Yesterday's Prayers"
                          : "Today's Prayers",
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
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.tight,
                        ),
                        child: _buildPrayerCard(context, prayer, state),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.battery_alert, color: AppColors.primary),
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
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  HapticsHelper.lightImpact();
                  context.read<DashboardBloc>().add(
                    DismissBatteryBannerEvent(),
                  );
                },
                child: const Text('Dismiss'),
              ),
              const SizedBox(width: AppSpacing.tight),
              ElevatedButton(
                onPressed: () {
                  HapticsHelper.lightImpact();
                  context.read<DashboardBloc>().add(
                    OpenBatteryOptimizationEvent(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(80, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Fix'),
              ),
            ],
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
          Icon(Icons.alarm_on_outlined, color: AppColors.primary),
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
          ElevatedButton(
            onPressed: () {
              HapticsHelper.lightImpact();
              context.read<DashboardBloc>().add(
                RequestExactAlarmPermissionEvent(),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Allow'),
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
          Icon(Icons.auto_awesome, color: AppColors.primary, size: 40),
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
          ElevatedButton(
            onPressed: () {
              HapticsHelper.mediumImpact();
              context.read<DashboardBloc>().add(ResetWeeklyStatsEvent());
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrectionBanner(BuildContext context, PrayerEntry entry) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.missedState.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.missedState.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.missedState),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  'Your ${DateFormat.MMMEd().format(dateFromEpochDay(entry.date))} ${entry.prayerName.nameOn(dateFromEpochDay(entry.date), attends: context.read<DashboardBloc>().state.settings?.jumuahEnabled ?? true)} was marked missed. Did you pray it?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: AppSpacing.tight,
            children: [
              TextButton(
                onPressed: () {
                  HapticsHelper.lightImpact();
                  context.read<DashboardBloc>().add(ConfirmCorrectionEvent());
                },
                child: Text(
                  'Yes, missed',
                  style: TextStyle(color: AppColors.missedState),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  HapticsHelper.mediumImpact();
                  context.read<DashboardBloc>().add(RejectCorrectionEvent());
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(100, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('I prayed it'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(
    BuildContext context,
    ({int current, int best}) streak,
  ) {
    final text = Theme.of(context).textTheme;
    final days = streak.current == 1 ? 'day' : 'days';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.standard),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: AppShapes.card.borderRadius,
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department_outlined,
            color: AppColors.primary,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.standard),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  streak.current == 0
                      ? 'One prayer starts a new streak'
                      : '${streak.current} $days in a row',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Best so far: ${streak.best}',
                  style: text.bodySmall?.copyWith(color: AppColors.missedState),
                ),
              ],
            ),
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
        borderRadius: AppShapes.card.borderRadius,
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
            child: Icon(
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
        borderRadius: AppShapes.card.borderRadius,
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.primary, size: 24),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  item.prayerName.arabicName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    color: AppColors.missedState,
                  ),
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
    final startsAt = state.todayTimes?.startOf(prayer.prayerName);
    // Nothing to tick before its time. A tick made early can still be undone.
    final upcoming =
        prayer.status == PrayerStatus.notLogged &&
        startsAt != null &&
        startsAt.isAfter(DateTime.now());

    Color cardColor = AppColors.surfaceVariant;
    Color textColor = AppColors.onSurface;
    Color borderCol = AppColors.outline.withValues(alpha: 0.1);

    if (isLogged) {
      cardColor = AppColors.primary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
      borderCol = AppColors.primary.withValues(alpha: 0.3);
    } else if (isMissed) {
      cardColor = AppColors.missedState.withValues(alpha: 0.08);
      textColor = AppColors.missedState;
      borderCol = AppColors.missedState.withValues(alpha: 0.25);
    } else if (isQaza) {
      cardColor = AppColors.secondary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
      borderCol = AppColors.secondary.withValues(alpha: 0.3);
    }

    return Semantics(
      button: true,
      enabled: !upcoming,
      checked: isLogged,
      child: GestureDetector(
        onTap: () {
          HapticsHelper.selectionClick();
          if (upcoming) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    'You can log ${prayer.prayerName.nameOn(startsAt, attends: _attendsJumuah(context))} from ${DateFormat.jm().format(startsAt)}.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            return;
          }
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
            borderRadius: AppShapes.card.borderRadius,
            border: Border.all(color: borderCol, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prayer.prayerName.nameOn(
                        dateFromEpochDay(prayer.date),
                        attends: _attendsJumuah(context),
                      ),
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
                      upcoming
                          ? 'Starts at ${DateFormat.jm().format(startsAt)}'
                          : prayer.status.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: isLogged
                            ? AppColors.primary
                            : upcoming
                            ? textColor.withValues(alpha: 0.75)
                            : AppColors.missedState,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        prayer.prayerName.arabicNameOn(
                          dateFromEpochDay(prayer.date),
                          attends: _attendsJumuah(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 22,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.standard),
                    if (isLogged)
                      Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 24,
                      )
                    else if (isMissed)
                      Icon(
                        Icons.radio_button_unchecked,
                        color: AppColors.missedState,
                        size: 24,
                      )
                    else if (isQaza)
                      const Icon(
                        Icons.stars,
                        color: AppColors.secondary,
                        size: 24,
                      )
                    else
                      Icon(
                        Icons.radio_button_unchecked,
                        color: AppColors.outline,
                        size: 24,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Qamar reacting to today's prayers. Selects only what changes the mood so
/// the per-second countdown does not rebuild it.
bool _attendsJumuah(BuildContext context) =>
    context.read<DashboardBloc>().state.settings?.jumuahEnabled ?? true;

class _DashboardMascot extends StatelessWidget {
  const _DashboardMascot();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      DashboardBloc,
      DashboardState,
      (QamarState, PrayerName?)
    >(
      selector: (s) {
        final open = s.todayPrayers.any(
          (p) =>
              p.prayerName == s.activePrayer &&
              p.status == PrayerStatus.notLogged,
        );
        return (
          QamarController.resolve(
            now: DateTime.now(),
            todayPrayers: s.todayPrayers,
            activePrayer: s.activePrayer,
            lastAction: s.lastAction,
            isWindowOpen: open,
            allPrayersDone:
                s.todayPrayers.isNotEmpty &&
                s.todayPrayers.every(
                  (p) => p.status == PrayerStatus.prayedOnTime,
                ),
            isLongAbsence: s.isLongAbsence,
            isFreshStart: s.isFreshStart,
          ),
          s.activePrayer,
        );
      },
      builder: (context, data) {
        final (mood, active) = data;
        final line = QamarController.resolveCopy(
          state: mood,
          activePrayer: active,
          rotationIndex: DateTime.now().day,
        );
        return QamarHost(
          state: mood,
          size: 112,
          activePrayer: active,
          copyLine: line,
          tooltip: QamarTooltipData(
            state: mood,
            activePrayerLine: active == null
                ? null
                : 'Now: ${active.displayName}',
          ),
        );
      },
    );
  }
}

typedef _HeroCardData = ({
  Duration countdown,
  PrayerName? nextPrayer,
  PrayerName? activePrayer,
  List<PrayerEntry> todayPrayers,
  String? city,
  bool attendsJumuah,
});

class _DashboardHeroCard extends StatelessWidget {
  const _DashboardHeroCard();

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return '00:00:00';
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  PrayerEntry? _activePrayerEntry(_HeroCardData data) {
    final active = data.activePrayer;
    if (active == null) return null;
    for (final prayer in data.todayPrayers) {
      if (prayer.prayerName == active) return prayer;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DashboardBloc, DashboardState, _HeroCardData>(
      selector: (state) => (
        countdown: state.countdown,
        nextPrayer: state.nextPrayer,
        activePrayer: state.activePrayer,
        todayPrayers: state.todayPrayers,
        city: state.settings?.city,
        attendsJumuah: state.settings?.jumuahEnabled ?? true,
      ),
      builder: (context, data) {
        final hasNext = data.nextPrayer != null;
        final today = DateTime.now();
        final attends = data.attendsJumuah;
        final nextName = hasNext
            ? data.nextPrayer!.nameOn(today, attends: attends)
            : 'Fajr';
        final arabicName = hasNext
            ? data.nextPrayer!.arabicNameOn(today, attends: attends)
            : 'الفجر';
        final entry = _activePrayerEntry(data);
        final showActions =
            entry != null && entry.status == PrayerStatus.notLogged;

        return Container(
          padding: const EdgeInsets.all(AppSpacing.major),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.hero, AppColors.heroEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.hero.withValues(alpha: 0.25),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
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
                            color: AppColors.onHero.withValues(alpha: 0.85),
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
                            color: AppColors.onHero,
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
                        color: AppColors.onHero,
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
                  _formatDuration(data.countdown),
                  style: const TextStyle(
                    fontFamily: 'Rubik',
                    fontSize: 48,
                    fontWeight: FontWeight.w300,
                    color: AppColors.onHero,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.tight),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: AppColors.onHero.withValues(alpha: 0.85),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      data.city ?? 'Local',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.onHero.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
              if (showActions) ...[
                const SizedBox(height: AppSpacing.standard),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${entry.prayerName.nameOn(today, attends: attends)} window is open',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.onHero,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.tight),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _logActivePrayer(
                              context,
                              entry.prayerName,
                              PrayerStatus.prayedOnTime,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.onHero,
                              foregroundColor: AppColors.hero,
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: const Text(
                              'Prayed',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.tight),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.onHero,
                              side: const BorderSide(color: AppColors.onHero),
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            onPressed: () => _logActivePrayer(
                              context,
                              entry.prayerName,
                              PrayerStatus.qaza,
                            ),
                            child: const Text(
                              'Qaza',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.tight),
                        Expanded(
                          child: TextButton(
                            onPressed: () => _logActivePrayer(
                              context,
                              entry.prayerName,
                              PrayerStatus.missed,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onHero.withValues(
                                alpha: 0.8,
                              ),
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: const Text(
                              'Missed',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _logActivePrayer(
    BuildContext context,
    PrayerName prayer,
    PrayerStatus status,
  ) {
    HapticsHelper.lightImpact();
    context.read<DashboardBloc>().add(
      LogPrayerEvent(prayerName: prayer, status: status),
    );
  }
}
