import '../models/lab_result.dart';

/// Stable clinical grouping for laboratory results.
///
/// Categories are for **organization only** — they are never presented as a
/// diagnosis or clinical interpretation.
enum ResultCategory {
  hematology('خونشناسی'),
  bloodGlucose('قند خون و دیابت'),
  lipids('چربی خون'),
  thyroid('تیروئید'),
  vitamins('ویتامین‌ها و مواد معدنی'),
  liverKidney('کبد و کلیه'),
  other('سایر آزمایش‌ها');

  /// Persian label shown in the UI.
  final String label;

  const ResultCategory(this.label);
}

/// A candidate rule: a canonical key, its category, and the aliases that
/// reliably identify it. Ordered most-specific first so broad patterns never
/// swallow a more precise one (e.g. «هموگلوبین A1c» before «هموگلوبین»).
class _Rule {
  final String key;
  final ResultCategory category;
  final List<String> aliases;
  const _Rule(this.key, this.category, this.aliases);
}

const List<_Rule> _rules = [
  // Blood glucose / diabetes (most specific first).
  _Rule('hba1c', ResultCategory.bloodGlucose, [
    'a1c',
    'hba1c',
    'hb a1c',
    'glycated hemoglobin',
    'glycosylated hemoglobin',
    'hemoglobin a1c',
    'هموگلوبین a1c',
    'هموگلوبین ای وان سی',
    'هموگلوبین گلیکوزیله',
  ]),
  _Rule('fbs', ResultCategory.bloodGlucose, [
    'fbs',
    'fasting blood sugar',
    'fasting glucose',
    'قند خون ناشتا',
    'قند ناشتا',
  ]),
  _Rule('glucose', ResultCategory.bloodGlucose, [
    'glucose',
    'blood sugar',
    'قند خون',
    'قند',
  ]),
  _Rule('insulin', ResultCategory.bloodGlucose, [
    'insulin',
    'انسولین',
    'اینسولین',
  ]),

  // Hematology.
  _Rule('hemoglobin', ResultCategory.hematology, [
    'hemoglobin',
    'haemoglobin',
    'hgb',
    'hb',
    'هموگلوبین',
  ]),
  _Rule('wbc', ResultCategory.hematology, [
    'wbc',
    'white blood cell',
    'white blood cells',
    'leukocyte',
    'leukocytes',
    'گلبول سفید',
    'گلبولهای سفید',
  ]),
  _Rule('rbc', ResultCategory.hematology, [
    'rbc',
    'red blood cell',
    'red blood cells',
    'erythrocyte',
    'گلبول قرمز',
    'گلبولهای قرمز',
  ]),
  _Rule('hematocrit', ResultCategory.hematology, [
    'hematocrit',
    'haematocrit',
    'hct',
    'packed cell volume',
    'pcv',
    'هماتوکریت',
  ]),
  _Rule('platelet', ResultCategory.hematology, [
    'platelet',
    'platelets',
    'plt',
    'thrombocyte',
    'پلاکت',
  ]),
  _Rule('mcv', ResultCategory.hematology, ['mcv', 'mean corpuscular volume']),
  _Rule('mch', ResultCategory.hematology, [
    'mch',
    'mean corpuscular hemoglobin',
  ]),
  _Rule('mchc', ResultCategory.hematology, [
    'mchc',
    'mean corpuscular hemoglobin concentration',
  ]),
  _Rule('neutrophil', ResultCategory.hematology, [
    'neutrophil',
    'neutrophils',
    'نوتروفیل',
  ]),
  _Rule('lymphocyte', ResultCategory.hematology, [
    'lymphocyte',
    'lymphocytes',
    'لنفوسیت',
  ]),

  // Lipids.
  _Rule('cholesterol', ResultCategory.lipids, [
    'cholesterol',
    'total cholesterol',
    'کلسترول تام',
    'کلسترول',
  ]),
  _Rule('ldl', ResultCategory.lipids, [
    'ldl',
    'ldl cholesterol',
    'low-density lipoprotein',
    'لیپوپروتئین کم چگالی',
  ]),
  _Rule('hdl', ResultCategory.lipids, [
    'hdl',
    'hdl cholesterol',
    'high-density lipoprotein',
    'لیپوپروتئین پر چگالی',
  ]),
  _Rule('triglycerides', ResultCategory.lipids, [
    'triglyceride',
    'triglycerides',
    'tg',
    'تری گلیسیرید',
    'تریگلیسیرید',
  ]),

  // Thyroid.
  _Rule('tsh', ResultCategory.thyroid, ['tsh', 'thyroid stimulating hormone']),
  _Rule('t4', ResultCategory.thyroid, ['t4', 'thyroxine', 'تیروکسین']),
  _Rule('t3', ResultCategory.thyroid, ['t3', 'triiodothyronine', 'تیرونیین']),
  _Rule('ft4', ResultCategory.thyroid, ['ft4', 'free t4', 't4 آزاد']),
  _Rule('ft3', ResultCategory.thyroid, ['ft3', 'free t3', 't3 آزاد']),

  // Vitamins and minerals.
  _Rule('vitaminD', ResultCategory.vitamins, [
    'vitamin d',
    'vitamin d3',
    '25-oh vitamin d',
    '25 hydroxyvitamin d',
    '25(oh)d',
    'ویتامین d',
    'ویتامین دی',
    '۲۵-هیدروکسی ویتامین د',
  ]),
  _Rule('vitaminB12', ResultCategory.vitamins, [
    'vitamin b12',
    'b12',
    'cobalamin',
    'ویتامین b12',
    'ویتامین ب۱۲',
  ]),
  _Rule('folate', ResultCategory.vitamins, [
    'folate',
    'folic acid',
    'اسید فولیک',
    'فولات',
  ]),
  _Rule('iron', ResultCategory.vitamins, [
    'iron',
    'serum iron',
    'آهن سرم',
    'آهن',
  ]),
  _Rule('ferritin', ResultCategory.vitamins, ['ferritin', 'فریتین']),
  _Rule('calcium', ResultCategory.vitamins, ['calcium', 'کلسیم', 'دسته']),
  _Rule('magnesium', ResultCategory.vitamins, ['magnesium', 'منیزیم']),
  _Rule('potassium', ResultCategory.vitamins, ['potassium', 'k', 'پتاسیم']),
  _Rule('sodium', ResultCategory.vitamins, ['sodium', 'na', 'سدیم']),

  // Liver and kidney.
  _Rule('creatinine', ResultCategory.liverKidney, ['creatinine', 'کراتینین']),
  _Rule('urea', ResultCategory.liverKidney, [
    'urea',
    'bun',
    'blood urea nitrogen',
    'اوره',
    'نیتروژن اوره خون',
  ]),
  _Rule('alt', ResultCategory.liverKidney, [
    'alt',
    'sgpt',
    'alanine aminotransferase',
    'آلانین آمینوترانسفراز',
  ]),
  _Rule('ast', ResultCategory.liverKidney, [
    'ast',
    'sgot',
    'aspartate aminotransferase',
    'آسپارتات آمینوترانسفراز',
  ]),
  _Rule('ggt', ResultCategory.liverKidney, [
    'ggt',
    'gamma-glutamyl transferase',
    'گاما گلوتامیل ترانسفراز',
  ]),
  _Rule('bilirubin', ResultCategory.liverKidney, [
    'bilirubin',
    'total bilirubin',
    'بیلی روبین',
  ]),
  _Rule('albumin', ResultCategory.liverKidney, ['albumin', 'آلبومین']),
];

String _normalize(String s) => s.trim().toLowerCase();

/// True when [n] (normalized) contains [p] as a whole token (for short codes)
/// or as a substring (for longer phrases).
bool _matches(String n, String p) {
  if (p.length >= 4) return n.contains(p);
  final tokens = n.split(RegExp(r'[\s/()،\-–._]'));
  return tokens.contains(p);
}

/// Resolves the category for a result name. Always returns a non-null result;
/// anything unknown or ambiguous falls back to [ResultCategory.other].
ResultCategory resolveResultCategory(String name) {
  final n = _normalize(name);
  if (n.isEmpty) return ResultCategory.other;
  for (final rule in _rules) {
    for (final alias in rule.aliases) {
      if (_matches(n, _normalize(alias))) return rule.category;
    }
  }
  return ResultCategory.other;
}

/// Resolves a stable canonical key for a result name. Returns `null` when no
/// reliable mapping exists, so unknown/ambiguous results are never merged.
String? canonicalTestKey(String name) {
  final n = _normalize(name);
  if (n.isEmpty) return null;
  for (final rule in _rules) {
    for (final alias in rule.aliases) {
      if (_matches(n, _normalize(alias))) return rule.key;
    }
  }
  return null;
}

/// Normalizes a unit string for compatibility comparison (lowercase, trimmed,
/// internal whitespace collapsed).
String normalizeUnit(String unit) =>
    unit.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// True when two units are compatible for historical comparison. When either
/// is empty we cannot verify, so we accept the match (best effort).
bool unitsCompatible(String a, String b) {
  final na = normalizeUnit(a);
  final nb = normalizeUnit(b);
  if (na.isEmpty || nb.isEmpty) return true;
  return na == nb;
}

/// Groups results by their resolved category, preserving input order within
/// each category. Returns only non-empty categories.
Map<ResultCategory, List<LabResult>> groupByCategory(List<LabResult> results) {
  final grouped = <ResultCategory, List<LabResult>>{};
  for (final result in results) {
    final category = result.category != null
        ? ResultCategory.values.asNameMap()[result.category]
        : null;
    final resolved = category ?? resolveResultCategory(result.name);
    grouped.putIfAbsent(resolved, () => []).add(result);
  }
  return grouped;
}

/// Ordered category keys in a stable display order (Hematology first, misc last).
List<ResultCategory> orderedCategories(
  Map<ResultCategory, List<LabResult>> grouped,
) {
  final order = ResultCategory.values.where(
    (c) => grouped.containsKey(c) && grouped[c]!.isNotEmpty,
  );
  return List.of(order);
}
