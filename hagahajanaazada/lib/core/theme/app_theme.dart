import 'package:flutter/material.dart';

import '../localization/app_language.dart';

/// Colour tokens from the Phase 2 design system.
abstract final class AppColors {
  static const primary = Color(0xFF0E5A4B);
  static const primaryPressed = Color(0xFF0A4A3D);
  static const primaryTint = Color(0xFFEEF5F2);
  static const gold = Color(0xFFA8834A);
  static const goldText = Color(0xFF7D5F2C);
  static const goldTint = Color(0xFFF7F1E6);
  static const ink = Color(0xFF15201C);
  static const muted = Color(0xFF56635E);
  static const line = Color(0xFFE2E8E5);
  static const surface = Color(0xFFF7F9F8);
  static const draftBg = Color(0xFFFFF4D6);
  static const draftFg = Color(0xFF5C4300);
}

/// Font family names, bundled in assets/fonts (see pubspec.yaml → fonts).
abstract final class AppFonts {
  /// Sacred text: Qur'an, hadith, supplications.
  static const sacred = 'Amiri';

  /// Arabic interface text. Also contains Latin glyphs (IBM Plex Sans), so it
  /// is a clean sans-serif fallback for Somali/English where the platform
  /// has no default font available (e.g. offline web).
  static const arabicUi = 'IBMPlexSansArabic';

  /// Fallback for all interface text. Must NOT contain [sacred]: Amiri has
  /// Latin glyphs too and would turn Somali/English text serif.
  static const uiFallback = <String>[arabicUi, 'Noto Sans Arabic'];

  /// Fallback for sacred text only.
  static const sacredFallback = <String>[sacred, arabicUi, 'Noto Naskh Arabic'];
}

abstract final class AppTheme {
  static ThemeData forLanguage(AppLanguage language) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
      fontFamily: language.isRtl ? AppFonts.arabicUi : null,
      fontFamilyFallback: AppFonts.uiFallback,
    );

    // Arabic needs extra line height so stacked diacritics never clip.
    final lineHeight = language.isRtl ? 1.6 : 1.45;
    final textTheme = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

    return base.copyWith(
      textTheme: textTheme.copyWith(
        bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 16, height: lineHeight + 0.15),
        bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 15, height: lineHeight + 0.1),
        bodySmall: textTheme.bodySmall?.copyWith(
          fontSize: 13,
          height: lineHeight,
          color: AppColors.muted,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: lineHeight - 0.1,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: lineHeight,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: lineHeight - 0.2,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    );
  }
}
