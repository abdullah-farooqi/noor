import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';

/// Full-screen adhan. Every way out of this screen silences the alarm.
class AdhanPage extends StatelessWidget {
  const AdhanPage({
    super.key,
    required this.prayer,
    required this.notificationId,
    this.repository,
    this.sound = '',
    this.jumuah = false,
  });

  final String sound;
  final bool jumuah;

  static const Duration snooze = Duration(minutes: 5);

  final PrayerName prayer;
  final int notificationId;
  final NotificationRepository? repository;

  Future<void> _stop(BuildContext context, {bool later = false}) async {
    HapticsHelper.mediumImpact();
    final repo = repository ?? getIt<NotificationRepository>();
    final messenger = ScaffoldMessenger.of(context);
    var result = await repo.stopAdhan(notificationId);
    if (later && result.isRight()) {
      const base = NotificationRepository.snoozeIdBase;
      result = await repo.scheduleAdhan(
        id: notificationId >= base ? notificationId : notificationId + base,
        prayer: prayer,
        scheduledTime: DateTime.now().add(snooze),
        sound: sound,
        jumuah: jumuah,
      );
    }
    if (result.isLeft()) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('That did not work. Swipe the notification away.'),
        ),
      );
      return;
    }
    if (context.mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stop(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenEdge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: QamarWidget(state: QamarState.attentive, size: 160),
                  ),
                  const SizedBox(height: AppSpacing.major),
                  Text(
                    jumuah ? 'الجمعة' : prayer.arabicName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 56,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Time for ${jumuah ? "Jumu'ah" : prayer.displayName}',
                    textAlign: TextAlign.center,
                    style: text.headlineMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.major),
                  ElevatedButton.icon(
                    onPressed: () => _stop(context),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('Stop adhan'),
                  ),
                  const SizedBox(height: AppSpacing.tight),
                  TextButton(
                    onPressed: () => _stop(context, later: true),
                    child: const Text('Remind me in 5 minutes'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
