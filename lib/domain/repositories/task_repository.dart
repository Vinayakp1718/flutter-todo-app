import '../entities/category.dart';
import '../entities/task.dart';

/// Contract for task data operations (Repository Pattern).
abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<Task?> getTaskById(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<Task> toggleCompletion(String id);
  Future<List<Task>> searchTasks(String query);
}

/// Contract for category data operations.
abstract class CategoryRepository {
  Future<List<Category>> getCategories();
  Future<Category> createCategory(Category category);
  Future<void> deleteCategory(String id);
  Future<Category?> getCategoryById(String id);
}
