import 'package:flutter/material.dart';

import '../localization/app_language.dart';

/// Colour tokens (UI/UX design system v2 — see docs/REFINEMENT.md).
abstract final class AppColors {
  static const primary = Color(0xFF145C48);
  static const primaryPressed = Color(0xFF0F4A3A);
  static const secondary = Color(0xFF23866D);
  static const primaryTint = Color(0xFFEEF5F1);
  static const gold = Color(0xFFC4A46B);

  /// Gold for TEXT (the accent itself is too light for text: 2.3:1).
  static const goldText = Color(0xFF6E5223);
  static const goldTint = Color(0xFFF4EEE2);
  static const ink = Color(0xFF1C2925);
  static const muted = Color(0xFF687770);
  static const line = Color(0xFFE4EAE6);

  /// Page background (warm off-white); cards sit on it in white.
  static const background = Color(0xFFF8F9F5);
  static const surface = Color(0xFFFFFFFF);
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
      scaffoldBackgroundColor: AppColors.background,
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
      // Deep green header with white title, as in the design.
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? AppColors.primary : Colors.white,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.primary,
          ),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    );
  }
}
