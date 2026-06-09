import 'package:flutter/material.dart';

/// Single source of truth for the app's visual language.
///
/// Palette: deep **emerald / teal** brand with warm amber + coral + indigo
/// accents on cool, near-white surfaces — a premium "foodie" look.
class AppTheme {
  const AppTheme._();

  // ── Brand palette ────────────────────────────────────────────────
  static const Color brand = Color(0xFF0EA081); // emerald-teal
  static const Color brandDeep = Color(0xFF0A6E5A);
  static const Color accent = Color(0xFFF4A93B); // warm amber
  static const Color coral = Color(0xFFFF6F61); // calories
  static const Color indigo = Color(0xFF6C5CE7); // servings
  static const Color rating = Color(0xFFFFC23C); // stars
  static const Color background = Color(0xFFEFF4F2);
  static const Color ink = Color(0xFF0C1F1B);

  /// Diagonal brand gradient used on the app bar and image scrims.
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF14B98F), brandDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: Brightness.light,
    ).copyWith(
      primary: brand,
      onPrimary: Colors.white,
      secondary: accent,
      surface: Colors.white,
      onSurface: ink,
      surfaceContainerHighest: const Color(0xFFE3ECE8),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shadowColor: brandDeep.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: brand.withValues(alpha: 0.10),
        labelStyle: const TextStyle(
          color: brandDeep,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
