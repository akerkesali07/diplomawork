import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int courseCount;
  final String gradient1;
  final String gradient2;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.courseCount = 0,
    this.gradient1 = '#6C63FF',
    this.gradient2 = '#4ECDC4',
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    Color parseColor(String? hex) {
      if (hex == null || hex.isEmpty) return const Color(0xFF6C63FF);
      final clean = hex.replaceAll('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    }

    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name'] ?? '',
      icon: IconData(
        (json['iconCode'] ?? 0xe14f) as int,
        fontFamily: 'MaterialIcons',
      ),
      color: parseColor(json['color'] as String?),
      courseCount: (json['courseCount'] ?? 0) as int,
      gradient1: json['gradient1'] ?? '#6C63FF',
      gradient2: json['gradient2'] ?? '#4ECDC4',
    );
  }
}
