import 'lab_result.dart';
import 'record_source.dart';

/// A structured laboratory test record owned by one family member.
class LabRecord {
  final String id;
  final String memberId;

  String title;
  DateTime testDate;
  String laboratory;
  String doctor;
  String notes;

  final List<LabResult> results;
  final RecordSource? source;

  final DateTime createdAt;
  DateTime modifiedAt;

  LabRecord({
    required this.id,
    required this.memberId,
    required this.title,
    required this.testDate,
    this.laboratory = '',
    this.doctor = '',
    this.notes = '',
    List<LabResult>? results,
    this.source,
    required this.createdAt,
    DateTime? modifiedAt,
  }) : results = results ?? [],
       modifiedAt = modifiedAt ?? createdAt;

  LabRecord copyWith({
    String? title,
    DateTime? testDate,
    String? laboratory,
    String? doctor,
    String? notes,
    List<LabResult>? results,
    RecordSource? source,
    DateTime? modifiedAt,
  }) {
    return LabRecord(
      id: id,
      memberId: memberId,
      title: title ?? this.title,
      testDate: testDate ?? this.testDate,
      laboratory: laboratory ?? this.laboratory,
      doctor: doctor ?? this.doctor,
      notes: notes ?? this.notes,
      results: results ?? this.results,
      source: source ?? this.source,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? DateTime.now(),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'memberId': memberId,
    'title': title,
    'testDate': testDate.toIso8601String(),
    'laboratory': laboratory,
    'doctor': doctor,
    'notes': notes,
    'results': results.map((r) => r.toJson()).toList(),
    'source': source?.toJson(),
    'createdAt': createdAt.toIso8601String(),
    'modifiedAt': modifiedAt.toIso8601String(),
  };

  factory LabRecord.fromJson(Map<String, dynamic> json) => LabRecord(
    id: json['id'] as String,
    memberId: json['memberId'] as String,
    title: json['title'] as String,
    testDate: DateTime.parse(json['testDate'] as String),
    laboratory: (json['laboratory'] as String?) ?? '',
    doctor: (json['doctor'] as String?) ?? '',
    notes: (json['notes'] as String?) ?? '',
    results: (json['results'] as List<dynamic>? ?? [])
        .map((e) => LabResult.fromJson(e as Map<String, dynamic>))
        .toList(),
    source: json['source'] == null
        ? null
        : RecordSource.fromJson(json['source'] as Map<String, dynamic>),
    createdAt: DateTime.parse(json['createdAt'] as String),
    modifiedAt: DateTime.parse(json['modifiedAt'] as String),
  );
}
