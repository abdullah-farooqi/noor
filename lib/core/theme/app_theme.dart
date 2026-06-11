import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const primary = Color(0xFF2D5A4A); // Deep Forest Green
  static const onPrimary = Color(0xFFFFFFFF);

  // Secondary
  static const secondary = Color(0xFFD4A373); // Warm Sand
  static const onSecondary = Color(0xFF1C1C1C);

  // Tertiary
  static const tertiary = Color(0xFF8B9DAF); // Soft Slate
  static const onTertiary = Color(0xFFFFFFFF);

  // Surface
  static const surface = Color(0xFFFDFCF8); // Warm White
  static const surfaceVariant = Color(0xFFF0EDE5); // Subtle contrast
  static const outline = Color(0xFFC8C5BC);

  // Error
  static const error = Color(0xFFB85C5C); // Muted Red

  // Prayer States
  static const prayedState = Color(0xFF4A7C6F); // Living Green
  static const qazaState = Color(0xFFD4A373); // Sand (gentle, not urgent)
  static const missedState = Color(
    0xFF9B8B7A,
  ); // Warm Gray (neutral, not punitive)
  static const celebration = Color(0xFFC4A574); // Gold (milestones only)

  // Qamar Mascot States (Section 2.3 of Mascot Design Doc)
  static const qamarGold = Color(0xFFC4A574); // Prayer window open — warm gold
  static const qamarBrightGold = Color(
    0xFFF5C842,
  ); // Just prayed — bright flash
  static const qamarDeepGold = Color(0xFFD4A373); // All complete — serene gold
  static const qamarSilver = Color(0xFFE8E4D9); // Idle — cool silver
  static const qamarMutedSilver = Color(
    0xFFB8B3A8,
  ); // Long absence — dignified, muted
  static const qamarBlueWhite = Color(0xFFD4E8F5); // Pre-dawn Fajr
  static const qamarFreshWhite = Color(
    0xFFFDFCF8,
  ); // Sunday reset — clean renewal
  static const qamarCopyText = Color(0xFF9B8B7A); // Copy line text (Rubik 14sp)
}

class AppSpacing {
  static const double micro = 4;
  static const double tight = 8;
  static const double standard = 16;
  static const double section = 24;
  static const double major = 32;
  static const double screenEdge = 24;
  static const double heroBreath = 64;
}

class AppShapes {
  static const button = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );
  static const card = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  );
  static const bottomSheet = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  );
  static const chip = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  static const textField = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide.none,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        surface: AppColors.surface,
        surfaceContainerHighest: AppColors.surfaceVariant,
        error: AppColors.error,
        outline: AppColors.outline,
      ),
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: GoogleFonts.rubikTextTheme().copyWith(
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.43,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          shape: AppShapes.button,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          shape: AppShapes.button,
          foregroundColor: AppColors.secondary,
          side: const BorderSide(color: AppColors.secondary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.missedState,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceVariant,
        elevation: 0,
        shape: AppShapes.card,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: AppShapes.textField,
        filled: true,
        fillColor: AppColors.surfaceVariant,
      ),
    );
  }
}
