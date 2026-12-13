import 'package:flutter/material.dart';

class AppColors {
  /// Follows the system setting; `main.dart` keeps it current. Colors that
  /// change with it are getters, so they cannot be used in `const` widgets.
  static bool isDark = false;

  static Color _pick(int light, int dark) => Color(isDark ? dark : light);

  // Primary
  static Color get primary => _pick(0xFF2D5A4A, 0xFF8FCBB2); // Forest Green
  static Color get onPrimary => _pick(0xFFFFFFFF, 0xFF0D1117);

  // Secondary
  static const secondary = Color(0xFFD4A373); // Warm Sand
  static const onSecondary = Color(0xFF1C1C1C);

  // Tertiary
  static const tertiary = Color(0xFF8B9DAF); // Soft Slate
  static const onTertiary = Color(0xFFFFFFFF);

  // Surface
  static Color get surface => _pick(0xFFFDFCF8, 0xFF0D1117); // Warm White
  static Color get surfaceVariant => _pick(0xFFF0EDE5, 0xFF161B22);
  static Color get outline => _pick(0xFFC8C5BC, 0xFF444C56);

  /// Body text on surfaces and tinted cards.
  static Color get onSurface => _pick(0xFF1C1C1C, 0xFFE8E4D9);

  // Error
  static Color get error => _pick(0xFFAC5050, 0xFFE08B8B); // Muted Red

  // Brand green block (home hero card): the same in both themes.
  static const hero = Color(0xFF2D5A4A);
  static const heroEnd = Color(0xFF3D6D5D);
  static const onHero = Color(0xFFFFFFFF);

  // Prayer States
  static const prayedState = Color(0xFF4A7C6F); // Living Green
  static const qazaState = Color(0xFFD4A373); // Sand (gentle, not urgent)
  // Warm Gray (neutral, not punitive); 4.5:1 on surfaces
  static Color get missedState => _pick(0xFF74685B, 0xFFB5AB9E);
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
  static Color get qamarCopyText => missedState; // Copy line (Rubik 14sp)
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
  static const _rubik = 'Rubik';
  static const _inter = 'Inter';
  static const _amiri = 'Amiri';

  /// Light or dark, following [AppColors.isDark].
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: _rubik,
      colorScheme: ColorScheme(
        brightness: AppColors.isDark ? Brightness.dark : Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onError: AppColors.onPrimary,
        surfaceContainerHighest: AppColors.surfaceVariant,
        error: AppColors.error,
        outline: AppColors.outline,
      ),
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w700,
        ),
        displaySmall: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          fontFamily: _rubik,
          fontWeight: FontWeight.w500,
        ),
        titleLarge: TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(
          fontFamily: _inter,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: _inter,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.43,
        ),
        bodySmall: TextStyle(
          fontFamily: _inter,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        labelLarge: TextStyle(
          fontFamily: _inter,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        labelMedium: TextStyle(
          fontFamily: _inter,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          fontFamily: _inter,
          fontSize: 11,
          fontWeight: FontWeight.w500,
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
          // Sand text is unreadable on the light surface; sand stays on the border.
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.secondary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: AppColors.missedState,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceVariant,
        elevation: 0,
        shape: AppShapes.card,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: AppShapes.textField,
        // A visible edge: fields often sit on cards of the same colour.
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.outline),
        ),
        filled: true,
        fillColor: AppColors.surfaceVariant,
      ),
    );
  }

  /// Arabic display family used inline across prayer UI.
  static const String arabicFontFamily = _amiri;
}
