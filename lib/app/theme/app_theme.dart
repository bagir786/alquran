import 'package:flutter/material.dart';

/// Defines the premium Midnight Emerald & Royal Gold dark theme design tokens and styles.
class AppTheme {
  AppTheme._();

  // Branding Colors
  static const Color primaryColor = Color(0xFF00B074); // Vibrant Emerald Green
  static const Color primaryLight = Color(0xFF1ED78B); // Minty highlight
  static const Color accentColor = Color(0xFFD4AF37); // Royal Gold
  static const Color accentLight = Color(0xFFFFD700); // Radiant Yellow-Gold

  // Background and Surfaces
  static const Color bgDarkStart = Color(
    0xFF070B0E,
  ); // Ultra-Dark Navy Blue-Black
  static const Color bgDarkEnd = Color(0xFF0A1F17); // Deep Forest Emerald Black
  static const Color cardBg = Color(
    0x1F1F352E,
  ); // Translucent glassmorphic dark-green
  static const Color cardBorder = Color(
    0x2B00B074,
  ); // Translucent emerald border

  // Text Colors
  static const Color textPrimary = Color(0xFFF5F7F8); // Crisp Off-White
  static const Color textSecondary = Color(0xFF90A4AE); // Cool Slate Grey
  static const Color textMuted = Color(0xFF546E7A); // Deep Slate Grey

  /// Returns the radial/linear background gradient used across premium screens.
  static Decoration get backgroundGradient => const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [bgDarkStart, bgDarkEnd],
      stops: [0.3, 1.0],
    ),
  );

  /// Beautiful custom glassmorphic container decoration.
  static Decoration get glassCardDecoration => BoxDecoration(
    color: cardBg,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: cardBorder, width: 1.2),
    boxShadow: const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 15, offset: Offset(0, 8)),
    ],
  );

  /// Beautiful dark theme schema.
  static ThemeData get darkTheme {
    final base = ThemeData.dark();
    return base.copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor:
          Colors.transparent, // Background is drawn via container gradients
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: accentColor,
        background: bgDarkStart,
        surface: cardBg,
        onPrimary: Colors.white,
        onSecondary: bgDarkStart,
        error: Color(0xFFEF5350),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: textMuted.withOpacity(0.3),
        thumbColor: accentColor,
        overlayColor: accentColor.withOpacity(0.2),
        trackHeight: 4.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        labelLarge: TextStyle(
          color: accentColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),
      iconTheme: const IconThemeData(color: textPrimary),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
