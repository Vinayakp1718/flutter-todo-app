import '../entities/category.dart';
import '../entities/task_priority.dart';
import '../entities/task_statistics.dart';
import '../repositories/task_repository.dart';

class GetCategories {
  const GetCategories(this._repository);
  final CategoryRepository _repository;

  Future<List<Category>> call() => _repository.getCategories();
}

class CreateCategory {
  const CreateCategory(this._repository);
  final CategoryRepository _repository;

  Future<Category> call(Category category) => _repository.createCategory(category);
}

class DeleteCategory {
  const DeleteCategory(this._repository);
  final CategoryRepository _repository;

  Future<void> call(String id) => _repository.deleteCategory(id);
}

/// Computes dashboard statistics from all tasks.
class GetTaskStatistics {
  const GetTaskStatistics(this._repository);
  final TaskRepository _repository;

  Future<TaskStatistics> call() async {
    final tasks = await _repository.getTasks();
    final now = DateTime.now();

    return TaskStatistics(
      total: tasks.length,
      completed: tasks.where((t) => t.isCompleted).length,
      pending: tasks.where((t) => !t.isCompleted).length,
      highPriority: tasks
          .where((t) => !t.isCompleted && t.priority == TaskPriority.high)
          .length,
      overdue: tasks.where((t) {
        if (t.isCompleted || t.dueDate == null) return false;
        return t.dueDate!.isBefore(now);
      }).length,
    );
  }
}
