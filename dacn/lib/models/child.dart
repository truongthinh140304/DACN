class Child {
  final int id;
  final int parentId;
  final String name;
  final int age;
  final String? avatarUrl;
  final DateTime? createdAt;
  final int? totalPoints;

  Child({
    required this.id,
    required this.parentId,
    required this.name,
    required this.age,
    this.avatarUrl,
    this.createdAt,
    this.totalPoints,
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] as int,
      parentId: json['parent_id'] as int,
      name: json['name'] as String,
      age: json['age'] as int,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : null),
      totalPoints: json['totalPoints'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name': name,
      'age': age,
      'avatar_url': avatarUrl,
      'createdAt': createdAt?.toIso8601String(),
      'totalPoints': totalPoints,
    };
  }
}

