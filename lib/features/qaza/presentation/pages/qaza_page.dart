import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/theme/animation_extensions.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/qaza/domain/entities/qaza_item.dart';
import 'package:noor/features/qaza/presentation/bloc/qaza_bloc.dart';

class QazaPage extends StatefulWidget {
  const QazaPage({super.key});

  @override
  State<QazaPage> createState() => _QazaPageState();
}

class _QazaPageState extends State<QazaPage> {
  // Store item IDs that are transitioning to completed
  final Set<int> _completingItemIds = {};

  String _formatEpochDay(int epochDay) {
    final date = DateTime.fromMillisecondsSinceEpoch(epochDay * 86400000);
    return DateFormat('EEEE, MMM d, y').format(date);
  }

  void _markAsCompleted(int qazaItemId) {
    HapticsHelper.mediumImpact();
    setState(() {
      _completingItemIds.add(qazaItemId);
    });

    // Wait for the collapse animation to run before firing the event
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        context.read<QazaBloc>().add(CompleteQazaItemEvent(qazaItemId));
        setState(() {
          _completingItemIds.remove(qazaItemId);
        });
      }
    });
  }

  void _showAddManualDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      // isScrollControlled lets the sheet grow taller than 50% of the screen
      // and prevents the Column from overflowing on smaller displays.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          // Padding adjusts for the soft keyboard if it ever appears,
          // and replaces the fixed EdgeInsets.all so bottom inset is respected.
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.standard,
              AppSpacing.standard,
              AppSpacing.standard,
              // Extra bottom padding so the sheet doesn't sit flush against
              // the nav bar on gesture-navigation devices.
              AppSpacing.standard + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Record Missed Prayer',
                  style: Theme.of(sheetCtx).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.tight),
                const Text(
                  'Select which prayer you missed to append to your Qaza queue.',
                  style: TextStyle(color: AppColors.missedState),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.standard),
                ...kDailyPrayers.map(
                  (prayer) => ListTile(
                    title: Text(
                      prayer.displayName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Text(
                      prayer.arabicName,
                      style: const TextStyle(color: AppColors.missedState),
                    ),
                    leading: const Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primary,
                    ),
                    onTap: () {
                      HapticsHelper.lightImpact();
                      context.read<QazaBloc>().add(
                        AddManualQazaItemEvent(prayer),
                      );
                      Navigator.pop(sheetCtx);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.tight),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'QAZA LEDGER',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle,
              color: AppColors.primary,
              size: 28,
            ),
            onPressed: () {
              HapticsHelper.lightImpact();
              _showAddManualDialog(context);
            },
          ),
          const SizedBox(width: AppSpacing.tight),
        ],
      ),
      body: BlocBuilder<QazaBloc, QazaState>(
        builder: (context, state) {
          if (state.status == QazaBlocStatus.loading ||
              state.status == QazaBlocStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.pendingItems.isEmpty && state.completedHistory.isEmpty) {
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<QazaBloc>().add(LoadQazaQueue());
              },
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  const Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.standard),
                  Text(
                    'All Caught Up!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.tight),
                  const Text(
                    'You have no pending Qaza prayers in your ledger.',
                    style: TextStyle(color: AppColors.missedState),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<QazaBloc>().add(LoadQazaQueue());
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenEdge,
                vertical: AppSpacing.standard,
              ),
              children: [
                // Summary Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.standard),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL PENDING',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${state.pendingItems.length} Prayers',
                              style: const TextStyle(
                                fontFamily: 'Rubik',
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.auto_awesome,
                        color: AppColors.secondary,
                        size: 36,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.standard),

                if (state.pendingItems.isNotEmpty) ...[
                  Text(
                    'Recovery Queue (FIFO)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.tight),
                  ...state.pendingItems.map((item) {
                    final isVisible = !_completingItemIds.contains(item.id);
                    return GracefulCollapse(
                      visible: isVisible,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.tight,
                        ),
                        child: _buildQueueItemCard(item),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.standard),
                ],

                if (state.completedHistory.isNotEmpty) ...[
                  Text(
                    'Completed History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.tight),
                  ...state.completedHistory.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.tight),
                      child: _buildHistoryItemCard(item),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQueueItemCard(QazaItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.standard,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_added_outlined,
              color: AppColors.error,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.standard),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.prayerName.displayName,
                      style: const TextStyle(
                        fontFamily: 'Rubik',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.prayerName.arabicName,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 15,
                        color: AppColors.missedState,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Missed on ${_formatEpochDay(item.missedDate)}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.missedState,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.tight),
          // Tactical Checkmark completion button
          IconButton(
            icon: const Icon(
              Icons.check_circle_outline,
              color: AppColors.primary,
              size: 30,
            ),
            onPressed: item.id != null
                ? () => _markAsCompleted(item.id!)
                : null,
          ).withQazaCompletedFeedback(context),
        ],
      ),
    );
  }

  Widget _buildHistoryItemCard(QazaItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.standard,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.standard),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.prayerName.displayName,
                      style: const TextStyle(
                        fontFamily: 'Rubik',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.prayerName.arabicName,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Recovered from ${_formatEpochDay(item.missedDate)}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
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
}
