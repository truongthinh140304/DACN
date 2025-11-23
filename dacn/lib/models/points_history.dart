class PointsHistory {
  final int id;
  final int childId;
  final int points;
  final String? note;
  final DateTime createdAt;

  PointsHistory({
    required this.id,
    required this.childId,
    required this.points,
    this.note,
    required this.createdAt,
  });

  factory PointsHistory.fromJson(Map<String, dynamic> json) {
    return PointsHistory(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      points: json['points'] as int,
      note: json['note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'points': points,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isPositive => points > 0;
}

