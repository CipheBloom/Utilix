import 'package:flutter/material.dart';

class ToolCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int toolCount;
  final bool isComingSoon;

  const ToolCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.toolCount,
    this.isComingSoon = false,
  });
}
