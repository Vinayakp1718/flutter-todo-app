import 'package:hive/hive.dart';

import '../../core/constants/hive_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/logging/app_logger.dart';
import '../models/task_model.dart';

/// Local Hive data source for tasks (offline-first).
abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getAllTasks();
  Future<TaskModel?> getTaskById(String id);
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  TaskLocalDataSourceImpl(this._box);

  final Box<TaskModel> _box;

  @override
  Future<List<TaskModel>> getAllTasks() async {
    try {
      return _box.values.toList();
    } catch (error, stackTrace) {
      AppLogger.error('Failed to read tasks', error, stackTrace);
      throw const CacheException('Failed to read tasks from Hive.');
    }
  }

  @override
  Future<TaskModel?> getTaskById(String id) async {
    try {
      return _box.get(id);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to read task $id', error, stackTrace);
      throw const CacheException('Failed to read task.');
    }
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    try {
      await _box.put(task.id, task);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to save task ${task.id}', error, stackTrace);
      throw const CacheException('Failed to save task.');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _box.delete(id);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to delete task $id', error, stackTrace);
      throw const CacheException('Failed to delete task.');
    }
  }
}

Future<Box<TaskModel>> openTasksBox() async {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  return Hive.openBox<TaskModel>(HiveConstants.tasksBox);
}
