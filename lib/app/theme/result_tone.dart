/// Classifies a lab result against its reference range *descriptively*.
///
/// This is a presentation helper only. It never diagnoses and never asserts
/// "normal" or "abnormal" — it only flags a value that falls outside a parsed
/// numeric reference range, using neutral language.
library;

import '../../core/models/lab_result.dart';
import 'app_colors.dart';

export 'app_colors.dart' show ResultTone;

/// Returns the tone for a result based on its reference range string.
///
/// When the range cannot be parsed into comparable numbers, [ResultTone.none]
/// is returned (no highlight).
ResultTone classifyResult(LabResult result) {
  final value = _firstNumber(result.value);
  if (value == null) return ResultTone.none;
  final range = _parseRange(result.referenceRange);
  if (range == null) return ResultTone.none;
  final low = range.min;
  final high = range.max;
  if (low != null && value < low) return ResultTone.outOfRange;
  if (high != null && value > high) return ResultTone.outOfRange;
  return ResultTone.within;
}

/// Parses "low–high", "< N" (max), or "> N" (min) from a reference string.
/// Returns (min, max); missing bound is null.
({double? min, double? max})? _parseRange(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final text = normalizeDigitsForParse(raw);

  // X–Y or X-Y range
  for (final sep in ['–', '-', '−', 'تا', 'الی']) {
    if (text.contains(sep)) {
      final parts = text.split(sep);
      if (parts.length == 2) {
        final a = _parseDoubleStrict(parts[0]);
        final b = _parseDoubleStrict(parts[1]);
        if (a != null && b != null) {
          return (min: a < b ? a : b, max: a < b ? b : a);
        }
        if (a != null) return (min: null, max: a);
        if (b != null) return (min: b, max: null);
      }
    }
  }

  // "< N" or "بیشتر از N"
  final lessMatch = RegExp(r'(<|کمتر از|کمتر)\s*([0-9]+(?:\.[0-9]+)?)')
      .firstMatch(text);
  if (lessMatch != null) {
    final n = double.tryParse(lessMatch.group(2)!);
    if (n != null) return (min: null, max: n);
  }
  final moreMatch = RegExp(r'(>|بیشتر از|بیشتر)\s*([0-9]+(?:\.[0-9]+)?)')
      .firstMatch(text);
  if (moreMatch != null) {
    final n = double.tryParse(moreMatch.group(2)!);
    if (n != null) return (min: n, max: null);
  }
  return null;
}

String normalizeDigitsForParse(String input) {
  const latin = '0123456789';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final ch in input.split('')) {
    final index = persian.indexOf(ch);
    if (index >= 0) {
      buffer.write(latin[index]);
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

double? _parseDoubleStrict(String s) {
  final m = RegExp(r'[0-9]+(?:\.[0-9]+)?').firstMatch(s);
  return m == null ? null : double.tryParse(m.group(0)!);
}

double? _firstNumber(String value) {
  final m = RegExp(r'[0-9]+(?:\.[0-9]+)?')
      .firstMatch(normalizeDigitsForParse(value));
  return m == null ? null : double.tryParse(m.group(0)!);
}

/// Neutral human-readable hint for an out-of-range value.
String outOfRangeLabel() => 'مقدار خارج از محدوده مرجع';
