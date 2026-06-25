import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/entities/task_priority.dart';
import '../../domain/entities/task_sort.dart';
import '../../core/extensions/priority_extensions.dart';

/// Utility helpers for filtering and sorting tasks.
class TaskListUtils {
  TaskListUtils._();

  static List<Task> applyFilter(List<Task> tasks, TaskFilter filter) {
    return switch (filter) {
      TaskFilter.all => tasks,
      TaskFilter.pending => tasks.where((t) => !t.isCompleted).toList(),
      TaskFilter.completed => tasks.where((t) => t.isCompleted).toList(),
      TaskFilter.highPriority => tasks
          .where((t) => !t.isCompleted && t.priority == TaskPriority.high)
          .toList(),
    };
  }

  static List<Task> applySearch(List<Task> tasks, String query) {
    if (query.trim().isEmpty) return tasks;
    final lower = query.toLowerCase();
    return tasks
        .where(
          (t) =>
              t.title.toLowerCase().contains(lower) ||
              t.description.toLowerCase().contains(lower),
        )
        .toList();
  }

  static List<Task> applySort(List<Task> tasks, TaskSort sort) {
    final sorted = List<Task>.from(tasks);
    switch (sort) {
      case TaskSort.dueDate:
        sorted.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case TaskSort.priority:
        sorted.sort(
          (a, b) => b.priority.sortWeight.compareTo(a.priority.sortWeight),
        );
      case TaskSort.createdDate:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return sorted;
  }
}
