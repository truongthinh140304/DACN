class Schedule {
  final int id;
  final int childId;
  final String type; // 'study', 'play', 'sleep', 'meal', 'other'
  final String startTime;
  final String endTime;
  final String date;
  final DateTime? createdAt;

  Schedule({
    required this.id,
    required this.childId,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.date,
    this.createdAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      type: json['type'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      date: json['date'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'type': type,
      'start_time': startTime,
      'end_time': endTime,
      'date': date,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get typeDisplayName {
    switch (type) {
      case 'study':
        return 'Học tập';
      case 'play':
        return 'Vui chơi';
      case 'sleep':
        return 'Ngủ';
      case 'meal':
        return 'Ăn uống';
      case 'other':
        return 'Khác';
      default:
        return type;
    }
  }
}

