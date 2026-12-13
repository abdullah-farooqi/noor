import 'package:flutter/material.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/widgets/qamar/qamar_state.dart';
import 'package:noor/core/widgets/qamar/qamar_widget.dart';

class QamarTooltipData {
  final QamarState state;
  final String? activePrayerLine;
  final String? planLine;

  const QamarTooltipData({
    required this.state,
    this.activePrayerLine,
    this.planLine,
  });
}

Future<void> showQamarTooltipSheet(
  BuildContext context,
  QamarTooltipData data,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final height = MediaQuery.of(sheetContext).size.height * 0.4;
      return SafeArea(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenEdge),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Center(
                          child: QamarWidget(
                            state: data.state,
                            size: 80,
                            showCopy: false,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.standard),
                        Text(
                          'Qamar',
                          style: Theme.of(sheetContext)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.tight),
                        Text(
                          "I'm here to help you find your way back to prayer. "
                          'One step at a time.',
                          style: TextStyle(
                            color: AppColors.missedState,
                            fontSize: 15,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (data.activePrayerLine != null) ...[
                          const SizedBox(height: AppSpacing.standard),
                          Text(
                            data.activePrayerLine!,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (data.planLine != null) ...[
                          const SizedBox(height: AppSpacing.tight),
                          Text(
                            data.planLine!,
                            style: TextStyle(color: AppColors.missedState),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.standard),
                ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
