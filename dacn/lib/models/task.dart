import 'package:flutter/material.dart';

class Task {
  final int id;
  final int childId;
  final String title;
  final String? description;
  final int reward;
  final String status; // 'pending', 'completed', 'approved'
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? colorHex; // Màu hiển thị trên lịch (hex string)

  Task({
    required this.id,
    required this.childId,
    required this.title,
    this.description,
    required this.reward,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.colorHex,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      reward: json['reward'] as int,
      status: json['status'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : null),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : (json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'])
              : null),
      colorHex: json['color_hex'] as String? ?? json['colorHex'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'title': title,
      'description': description,
      'reward': reward,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'color_hex': colorHex,
    };
  }

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Chờ thực hiện';
      case 'completed':
        return 'Đã hoàn thành';
      case 'approved':
        return 'Đã duyệt';
      default:
        return status;
    }
  }

  bool get isCompleted => status == 'completed' || status == 'approved';
}

