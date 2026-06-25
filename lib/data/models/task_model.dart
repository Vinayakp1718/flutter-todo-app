import 'package:hive/hive.dart';

import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';

/// Hive persistence model for [Task].
class TaskModel {
  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.priorityIndex,
    required this.categoryId,
    required this.createdAtMillis,
    required this.updatedAtMillis,
    this.dueDateMillis,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final int priorityIndex;
  final String categoryId;
  final int createdAtMillis;
  final int updatedAtMillis;
  final int? dueDateMillis;

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      priority: TaskPriority.values[priorityIndex],
      categoryId: categoryId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMillis),
      dueDate: dueDateMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(dueDateMillis!)
          : null,
    );
  }

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      priorityIndex: task.priority.index,
      categoryId: task.categoryId,
      createdAtMillis: task.createdAt.millisecondsSinceEpoch,
      updatedAtMillis: task.updatedAt.millisecondsSinceEpoch,
      dueDateMillis: task.dueDate?.millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'isCompleted': isCompleted,
        'priorityIndex': priorityIndex,
        'categoryId': categoryId,
        'createdAtMillis': createdAtMillis,
        'updatedAtMillis': updatedAtMillis,
        'dueDateMillis': dueDateMillis,
      };

  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
      priorityIndex: map['priorityIndex'] as int? ?? 1,
      categoryId: map['categoryId'] as String,
      createdAtMillis: map['createdAtMillis'] as int,
      updatedAtMillis: map['updatedAtMillis'] as int,
      dueDateMillis: map['dueDateMillis'] as int?,
    );
  }
}

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return TaskModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer.writeMap(obj.toMap());
  }
}
