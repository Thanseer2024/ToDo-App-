import 'package:flutter/material.dart';

class Category {
  final String id;
  final String title;
  final String emoji;
  final int taskCount;
  final Color? color;

  Category({
    required this.id,
    required this.title,
    required this.emoji,
    this.taskCount = 0,
    this.color,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'emoji': emoji,
    'taskCount': taskCount,
    'color': color?.value,
  };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'],
    title: json['title'],
    emoji: json['emoji'],
    taskCount: json['taskCount'] ?? 0,
    color: json['color'] != null ? Color(json['color']) : null,
  );
}
