/// A single structured laboratory result entry (a row in a lab report).
class LabResult {
  String name;
  String value;
  String unit;

  /// Human-readable reference range, e.g. «۷۰–۹۹». May be empty.
  String referenceRange;

  /// Optional clinical grouping (e.g. «خونشناسی»). Present when the resolver or
  /// the user assigned a category; `null` means "unassigned". This is used for
  /// organization only — it is never a diagnosis or clinical interpretation.
  String? category;

  /// Optional stable canonical identity for the test (e.g. `fbs`, `ldl`).
  /// Stored only when the mapping is reliable; `null` means "no trusted key".
  /// Used later for historical comparison across checkups.
  String? testKey;

  LabResult({
    required this.name,
    required this.value,
    this.unit = '',
    this.referenceRange = '',
    this.category,
    this.testKey,
  });

  LabResult copyWith({
    String? name,
    String? value,
    String? unit,
    String? referenceRange,
    String? category,
    String? testKey,
  }) {
    return LabResult(
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      referenceRange: referenceRange ?? this.referenceRange,
      category: category ?? this.category,
      testKey: testKey ?? this.testKey,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'value': value,
    'unit': unit,
    'referenceRange': referenceRange,
    'category': category,
    'testKey': testKey,
  };

  factory LabResult.fromJson(Map<String, dynamic> json) => LabResult(
    name: json['name'] as String,
    value: json['value'] as String,
    unit: (json['unit'] as String?) ?? '',
    referenceRange: (json['referenceRange'] as String?) ?? '',
    category: json['category'] as String?,
    testKey: json['testKey'] as String?,
  );
}
