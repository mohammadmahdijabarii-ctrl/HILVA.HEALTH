import 'package:flutter/material.dart';

/// HILVA design tokens — minimal, colorful health-app aesthetic inspired by
/// Google Fit / Google Health: warm-white base, teal primary, pastel accents.
class AppColors {
  AppColors._();

  // Surfaces
  static const Color background = Color(0xFFF7FAF9);
  static const Color backgroundEnd = Color(0xFFEDF4F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEFF5F3);

  // Brand — teal
  static const Color primary = Color(0xFF008577);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFD5EFEA);
  static const Color onPrimaryContainer = Color(0xFF0B5D51);
  static const Color primarySoft = Color(0xFFE2F5EF);

  // Secondary teal
  static const Color secondary = Color(0xFF14B8A6);
  static const Color secondaryContainer = Color(0xFFE2F5EF);
  static const Color onSecondaryContainer = Color(0xFF0B6B60);

  // Text
  static const Color textPrimary = Color(0xFF203632);
  static const Color textSecondary = Color(0xFF7B8985);
  static const Color textTertiary = Color(0xFFA9B7B3);

  // Lines
  static const Color outline = Color(0xFFE4ECE8);
  static const Color outlineStrong = Color(0xFFD3DED9);

  // Pastel accents (icon containers / soft highlights)
  static const Color accentMint = Color(0xFFE2F5EF);
  static const Color onAccentMint = Color(0xFF0E7E68);
  static const Color accentBlue = Color(0xFFE8F1FC);
  static const Color onAccentBlue = Color(0xFF3568A8);
  static const Color accentLavender = Color(0xFFF0EBFA);
  static const Color onAccentLavender = Color(0xFF5B4B99);
  static const Color accentPeach = Color(0xFFFFF0E5);
  static const Color onAccentPeach = Color(0xFFC4662E);

  // Semantic — within reference
  static const Color positive = Color(0xFF16A34A);
  static const Color positiveContainer = Color(0xFFE7F8EF);
  static const Color onPositiveContainer = Color(0xFF15803D);

  // Semantic — outside / flagged
  static const Color warning = Color(0xFFB45309);
  static const Color warningContainer = Color(0xFFFDF3E3);
  static const Color onWarningContainer = Color(0xFF92600A);

  // Semantic — destructive
  static const Color critical = Color(0xFFDC2626);
  static const Color criticalContainer = Color(0xFFFDE5E5);
  static const Color onCriticalContainer = Color(0xFFBE1F1F);

  // Semantic — informational / neutral
  static const Color info = Color(0xFF0F766E);
  static const Color infoContainer = Color(0xFFE6FAF7);
  static const Color onInfoContainer = Color(0xFF0F766E);

  static const Color pending = Color(0xFF475569);
  static const Color pendingContainer = Color(0xFFEEF1F5);

  // Ambient wash
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, backgroundEnd],
  );
}

/// Tone classification for a laboratory result value.
enum ResultTone { none, within, outOfRange }

class ResultToneColors {
  final Color foreground;
  final Color container;

  const ResultToneColors({required this.foreground, required this.container});

  static ResultToneColors of(ResultTone tone) {
    switch (tone) {
      case ResultTone.none:
        return const ResultToneColors(
          foreground: AppColors.textSecondary,
          container: AppColors.surfaceVariant,
        );
      case ResultTone.within:
        return const ResultToneColors(
          foreground: AppColors.onPositiveContainer,
          container: AppColors.positiveContainer,
        );
      case ResultTone.outOfRange:
        return const ResultToneColors(
          foreground: AppColors.onWarningContainer,
          container: AppColors.warningContainer,
        );
    }
  }
}
