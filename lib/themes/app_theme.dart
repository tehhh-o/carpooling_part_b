import 'package:flutter/material.dart';

class AppTheme {
  static const _seed = Color(0xFF2E7D32);

  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;

  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;

  static TextTheme _textTheme(ColorScheme cs) {
    return TextTheme(
      // Big titles (screens)
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: cs.onSurface,
      ),
      // Section headers
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: cs.onSurface,
      ),
      // Smaller titles / list titles
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
      // Labels (form labels, chips)
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
      // Body paragraph
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w400,
        color: cs.onSurface,
      ),
      // Helper/caption text
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w400,
        color: cs.onSurfaceVariant,
      ),
    );
  }

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 46, 125, 50),
      brightness: Brightness.light,
    ),
    textTheme: _textTheme(
      ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light),
    ),

    scaffoldBackgroundColor: Colors.white,

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      toolbarHeight: 66,
      scrolledUnderElevation: 0,
    ),

    cardTheme: CardThemeData(
      // elevation: 2,
      //margin: EdgeInsets.symmetric(vertical: s8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(r16),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(r12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(r12),
        borderSide: BorderSide(width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(r12),
        borderSide: BorderSide(width: 2, color: _seed),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: s16,
        vertical: s16,
      ),
      filled: true,
      fillColor: Color(0xFFF7FAF7),
      hintStyle: TextStyle(fontSize: 14),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r12)),
        textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r12)),
        textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(r12),
      ),
      contentTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: _seed,
      unselectedItemColor: Colors.grey[600],
      showSelectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    dividerTheme: DividerThemeData(
      thickness: 1,
      color: Colors.grey.shade300,
      space: s24,
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
    textTheme: _textTheme(
      ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
    ),

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      toolbarHeight: 64,
    ),

    cardTheme: CardThemeData(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: s8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r16)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(r12)),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: s16,
        vertical: s16,
      ),
      filled: true,
      fillColor: const Color(0xFF1B1F1B),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r12)),
      contentTextStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
