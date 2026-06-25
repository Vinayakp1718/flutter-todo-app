import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._localDataSource);

  final TaskLocalDataSource _localDataSource;

  @override
  Future<List<Task>> getTasks() async {
    try {
      final models = await _localDataSource.getAllTasks();
      return models.map((m) => m.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      final model = await _localDataSource.getTaskById(id);
      return model?.toEntity();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Task> createTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await _localDataSource.saveTask(model);
      return task;
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Task> updateTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await _localDataSource.saveTask(model);
      return task;
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _localDataSource.deleteTask(id);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Task> toggleCompletion(String id) async {
    try {
      final model = await _localDataSource.getTaskById(id);
      if (model == null) throw const NotFoundException('Task not found');

      final updated = TaskModel(
        id: model.id,
        title: model.title,
        description: model.description,
        isCompleted: !model.isCompleted,
        priorityIndex: model.priorityIndex,
        categoryId: model.categoryId,
        createdAtMillis: model.createdAtMillis,
        updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        dueDateMillis: model.dueDateMillis,
      );
      await _localDataSource.saveTask(updated);
      return updated.toEntity();
    } on NotFoundException catch (e) {
      throw NotFoundFailure(e.message);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<List<Task>> searchTasks(String query) async {
    final tasks = await getTasks();
    if (query.trim().isEmpty) return tasks;

    final lower = query.toLowerCase();
    return tasks
        .where(
          (task) =>
              task.title.toLowerCase().contains(lower) ||
              task.description.toLowerCase().contains(lower),
        )
        .toList();
  }
}
