import 'package:flutter/material.dart';
import 'package:noor/core/theme/app_theme.dart';

/// Full-screen "could not load" message with a retry button.
class LoadFailure extends StatelessWidget {
  const LoadFailure({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Column(
          children: [
            Icon(Icons.cloud_off, size: 48, color: AppColors.missedState),
            const SizedBox(height: AppSpacing.standard),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.section),
            ElevatedButton(onPressed: onRetry, child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}
