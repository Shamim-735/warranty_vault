import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  final String label;
  const AppThemeMode(this.label);

  ThemeMode get flutterThemeMode => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };

  static AppThemeMode fromName(String? name, {bool? legacyDarkMode}) {
    if (name != null) {
      for (final mode in AppThemeMode.values) {
        if (mode.name == name) return mode;
      }
    }
    if (legacyDarkMode != null) {
      return legacyDarkMode ? AppThemeMode.dark : AppThemeMode.light;
    }
    return AppThemeMode.dark;
  }
}

enum AppAccentTheme {
  voltLime(
    label: 'Volt Lime',
    primary: Color(0xFFD4FF2A),
    secondary: Color(0xFFA3E635),
    onPrimary: Color(0xFF0A0A0C),
  ),
  iosBlue(
    label: 'iOS Blue',
    primary: Color(0xFF0A84FF),
    secondary: Color(0xFF5AC8FA),
    onPrimary: Color(0xFFFFFFFF),
  ),
  emerald(
    label: 'Emerald',
    primary: Color(0xFF30D158),
    secondary: Color(0xFF63E6BE),
    onPrimary: Color(0xFF06120A),
  ),
  sunsetCoral(
    label: 'Sunset Coral',
    primary: Color(0xFFFF6B4A),
    secondary: Color(0xFFFF9F0A),
    onPrimary: Color(0xFFFFFFFF),
  );

  final String label;
  final Color primary;
  final Color secondary;
  final Color onPrimary;

  const AppAccentTheme({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.onPrimary,
  });

  static AppAccentTheme fromName(String? name) {
    return AppAccentTheme.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AppAccentTheme.voltLime,
    );
  }
}

class AppTheme {
  // Authentic iOS OLED Dark & Grouped Light palette
  static const Color darkCanvas = Color(0xFF000000);
  static const Color darkCard = Color(0xFF161618);
  static const Color darkElevated = Color(0xFF1C1C1E);
  static const Color darkMuted = Color(0xFF8E8E93);

  static const Color lightCanvas = Color(0xFFF2F2F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFE5E5EA);
  static const Color lightMuted = Color(0xFF6E6E73);

  static const PageTransitionsTheme _iosPageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
    },
  );

  static TextTheme _thinTextTheme(Color primaryColor, Color mutedColor) => TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w300, color: primaryColor, letterSpacing: -0.6),
        displayMedium: TextStyle(fontWeight: FontWeight.w300, color: primaryColor, letterSpacing: -0.5),
        headlineLarge: TextStyle(fontWeight: FontWeight.w400, color: primaryColor, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w400, color: primaryColor, letterSpacing: -0.4),
        titleLarge: TextStyle(fontWeight: FontWeight.w400, color: primaryColor, letterSpacing: -0.3),
        titleMedium: TextStyle(fontWeight: FontWeight.w400, color: primaryColor, letterSpacing: -0.2),
        bodyLarge: TextStyle(fontWeight: FontWeight.w400, color: primaryColor),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, color: primaryColor),
        bodySmall: TextStyle(fontWeight: FontWeight.w400, color: mutedColor),
        labelLarge: TextStyle(fontWeight: FontWeight.w500, color: primaryColor),
        labelMedium: TextStyle(fontWeight: FontWeight.w400, color: mutedColor),
        labelSmall: TextStyle(fontWeight: FontWeight.w400, color: mutedColor),
      );

  static ThemeData darkTheme(AppAccentTheme accent) {
    final scheme = ColorScheme.dark(
      primary: accent.primary,
      onPrimary: accent.onPrimary,
      secondary: accent.secondary,
      onSecondary: accent.onPrimary,
      surface: darkCard,
      onSurface: Colors.white,
      onSurfaceVariant: darkMuted,
      error: const Color(0xFFFF453A),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkCanvas,
      textTheme: _thinTextTheme(Colors.white, darkMuted),
      pageTransitionsTheme: _iosPageTransitions,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.white.withValues(alpha: 0.06),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: accent.primary,
        scaffoldBackgroundColor: darkCanvas,
        barBackgroundColor: darkCard,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.08),
        thickness: 0.6,
        space: 0.6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkElevated,
        hintStyle: const TextStyle(color: darkMuted, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent.primary.withValues(alpha: 0.8), width: 1.4),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent.primary,
          foregroundColor: accent.onPrimary,
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
    );
  }

  static ThemeData lightTheme(AppAccentTheme accent) {
    final effectiveAccent = accent == AppAccentTheme.voltLime
        ? const Color(0xFF7FA600)
        : accent.primary;
    final effectiveOnPrimary =
        accent == AppAccentTheme.voltLime ? Colors.white : accent.onPrimary;

    final scheme = ColorScheme.light(
      primary: effectiveAccent,
      onPrimary: effectiveOnPrimary,
      secondary: accent.secondary,
      onSecondary: effectiveOnPrimary,
      surface: lightCard,
      onSurface: const Color(0xFF000000),
      onSurfaceVariant: lightMuted,
      error: const Color(0xFFFF3B30),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightCanvas,
      textTheme: _thinTextTheme(const Color(0xFF000000), lightMuted),
      pageTransitionsTheme: _iosPageTransitions,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.black.withValues(alpha: 0.04),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: effectiveAccent,
        scaffoldBackgroundColor: lightCanvas,
        barBackgroundColor: lightCard,
      ),
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.black.withValues(alpha: 0.08),
        thickness: 0.6,
        space: 0.6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightElevated.withValues(alpha: 0.8),
        hintStyle: const TextStyle(color: lightMuted, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: effectiveAccent, width: 1.4),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: effectiveAccent,
          foregroundColor: effectiveOnPrimary,
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
    );
  }
}
