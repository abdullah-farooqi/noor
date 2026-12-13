import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/theme/app_theme.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  tearDown(() => AppColors.isDark = false);

  for (final dark in [false, true]) {
    test('text is readable in ${dark ? 'dark' : 'light'} mode', () {
      AppColors.isDark = dark;
      for (final surface in [AppColors.surface, AppColors.surfaceVariant]) {
        for (final text in [
          AppColors.primary,
          AppColors.onSurface,
          AppColors.missedState,
        ]) {
          expect(_ratio(text, surface), greaterThanOrEqualTo(4.5));
        }
      }
      expect(
        _ratio(AppColors.onPrimary, AppColors.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
