import '../models/family_member.dart';
import '../models/lab_record.dart';

/// The complete persisted state of the application.
class AppData {
  /// Version of the persisted schema. Bumped when the shape changes; older
  /// files without this field default to 1 and keep loading.
  final int schemaVersion;
  final List<FamilyMember> families;
  String? activeMemberId;
  final List<LabRecord> records;
  final bool seeded;

  AppData({
    this.schemaVersion = currentSchemaVersion,
    required this.families,
    this.activeMemberId,
    required this.records,
    this.seeded = false,
  });

  /// The current persisted schema version.
  static const int currentSchemaVersion = 2;

  bool get hasFamilies => families.isNotEmpty;

  FamilyMember? get activeMember {
    if (activeMemberId == null) return null;
    for (final m in families) {
      if (m.id == activeMemberId) return m;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'families': families.map((f) => f.toJson()).toList(),
    'activeMemberId': activeMemberId,
    'records': records.map((r) => r.toJson()).toList(),
    'seeded': seeded,
  };

  factory AppData.fromJson(Map<String, dynamic> json) => AppData(
    schemaVersion: (json['schemaVersion'] as int?) ?? 1,
    families: (json['families'] as List<dynamic>? ?? [])
        .map((e) => FamilyMember.fromJson(e as Map<String, dynamic>))
        .toList(),
    activeMemberId: json['activeMemberId'] as String?,
    records: (json['records'] as List<dynamic>? ?? [])
        .map((e) => LabRecord.fromJson(e as Map<String, dynamic>))
        .toList(),
    seeded: (json['seeded'] as bool?) ?? false,
  );
}
