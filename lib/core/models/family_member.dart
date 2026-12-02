/// A family member profile. Each medical record belongs to exactly one member.
class FamilyMember {
  final String id;
  String name;
  final DateTime createdAt;

  FamilyMember({required this.id, required this.name, required this.createdAt});

  FamilyMember copyWith({String? name}) {
    return FamilyMember(id: id, name: name ?? this.name, createdAt: createdAt);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
    id: json['id'] as String,
    name: json['name'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
