import 'task_priority.dart';

/// Core task entity used across domain and presentation layers.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.priority,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final TaskPriority priority;
  final String categoryId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    TaskPriority? priority,
    String? categoryId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
    );
  }
}
