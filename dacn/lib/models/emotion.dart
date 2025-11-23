class Emotion {
  final int id;
  final int childId;
  final String mood; // 'happy', 'sad', 'angry', 'excited', 'calm', 'tired', 'anxious'
  final String date;
  final String? note;
  final DateTime? createdAt;

  Emotion({
    required this.id,
    required this.childId,
    required this.mood,
    required this.date,
    this.note,
    this.createdAt,
  });

  factory Emotion.fromJson(Map<String, dynamic> json) {
    return Emotion(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      mood: json['mood'] as String,
      date: json['date'] as String,
      note: json['note'] as String?,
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
      'mood': mood,
      'date': date,
      'note': note,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get moodDisplayName {
    switch (mood) {
      case 'happy':
        return 'Vui vẻ';
      case 'sad':
        return 'Buồn';
      case 'angry':
        return 'Tức giận';
      case 'excited':
        return 'Hào hứng';
      case 'calm':
        return 'Bình tĩnh';
      case 'tired':
        return 'Mệt mỏi';
      case 'anxious':
        return 'Lo lắng';
      default:
        return mood;
    }
  }
}

