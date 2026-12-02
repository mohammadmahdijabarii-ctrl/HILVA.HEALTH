import 'package:flutter/material.dart';

/// Font family used throughout the app.
const String kFontFamily = 'Vazirmatn';

class AppTypography {
  AppTypography._();

  /// Baseline text style carrying the Vazirmatn family; component styles are
  /// combined with this so weight and family stay consistent.
  static const TextStyle base = TextStyle(
    fontFamily: kFontFamily,
    inherit: true,
  );

  static const TextStyle display = TextStyle(
    fontSize: 34,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 21,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16.5,
    height: 1.35,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.05,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 1.6,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12.5,
    height: 1.55,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle metricValue = TextStyle(
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11.5,
    height: 1.4,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.02,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.01,
  );

  /// Compact uppercase-style heading for date groups on the timeline.
  static const TextStyle groupHeading = TextStyle(
    fontSize: 12.5,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.01,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.02,
  );

  static const TextStyle wordmark = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
  );
}
