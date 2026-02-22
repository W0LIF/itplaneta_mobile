import 'package:flutter/material.dart';

enum TaskStatus { active, overdue, completed }
enum TaskCategory { documents, payments, utilities, transport, all }

class Task {
  final String id;
  final String title;
  final IconData icon;
  final TaskCategory category;
  final TaskStatus status;
  final String? deadline;
  final int? progress;
  final String? currentStep;
  final String? detail;

  Task({
    required this.id,
    required this.title,
    required this.icon,
    required this.category,
    required this.status,
    this.deadline,
    this.progress,
    this.currentStep,
    this.detail,
  });

  // Для фильтрации
  bool matchesCategory(TaskCategory filterCategory) {
    if (filterCategory == TaskCategory.all) return true;
    return category == filterCategory;
  }
}

// Расширение для получения цвета статуса
extension TaskStatusExtension on TaskStatus {
  Color get startColor {
    switch (this) {
      case TaskStatus.active:
        return const Color(0xFF00F0FF);
      case TaskStatus.overdue:
        return const Color(0xFFFF1A6B);
      case TaskStatus.completed:
        return const Color(0xFF00E676);
    }
  }

  Color get endColor {
    switch (this) {
      case TaskStatus.active:
        return const Color(0xFF0088AA);
      case TaskStatus.overdue:
        return const Color(0xFFAA0044);
      case TaskStatus.completed:
        return const Color(0xFF00AA55);
    }
  }

  IconData get icon {
    switch (this) {
      case TaskStatus.completed:
        return Icons.check_circle;
      case TaskStatus.overdue:
        return Icons.warning;
      default:
        return Icons.task;
    }
  }
}

// Расширение для категорий
extension TaskCategoryExtension on TaskCategory {
  String get displayName {
    switch (this) {
      case TaskCategory.all:
        return 'Все';
      case TaskCategory.documents:
        return 'Документы';
      case TaskCategory.payments:
        return 'Платежи';
      case TaskCategory.utilities:
        return 'ЖКХ';
      case TaskCategory.transport:
        return 'Транспорт';
    }
  }
}