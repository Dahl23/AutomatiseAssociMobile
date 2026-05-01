class Member {
  const Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.photoPath,
  });

  final String id;
  final String name;
  final String phone;
  final DateTime createdAt;
  final String? photoPath;

  Member copyWith({
    String? id,
    String? name,
    String? phone,
    DateTime? createdAt,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
    );
  }
}
