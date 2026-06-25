import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../data/datasource/category_local_datasource.dart';
import '../../data/datasource/task_local_datasource.dart';
import '../../data/models/category_model.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/task_usecases.dart';
import '../../services/notification_service.dart';
import '../../services/theme_service.dart';
import '../../core/constants/hive_constants.dart';

// ─── Infrastructure ─────────────────────────────────────────────────────────

final hiveInitProvider = FutureProvider<void>((ref) async {
  // Hive is initialized in main() before runApp.
});

final tasksBoxProvider = Provider<Box<TaskModel>>((ref) {
  return Hive.box<TaskModel>(HiveConstants.tasksBox);
});

final categoriesBoxProvider = Provider<Box<CategoryModel>>((ref) {
  return Hive.box<CategoryModel>(HiveConstants.categoriesBox);
});

final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>((ref) {
  return TaskLocalDataSourceImpl(ref.watch(tasksBoxProvider));
});

final categoryLocalDataSourceProvider = Provider<CategoryLocalDataSource>((ref) {
  return CategoryLocalDataSourceImpl(ref.watch(categoriesBoxProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskLocalDataSourceProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.watch(categoryLocalDataSourceProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final themeServiceProvider = FutureProvider<ThemeService>((ref) async {
  return ThemeService.create();
});

// ─── Use Cases ────────────────────────────────────────────────────────────────

final createTaskProvider = Provider((ref) {
  return CreateTask(ref.watch(taskRepositoryProvider));
});

final updateTaskProvider = Provider((ref) {
  return UpdateTask(ref.watch(taskRepositoryProvider));
});

final deleteTaskProvider = Provider((ref) {
  return DeleteTask(ref.watch(taskRepositoryProvider));
});

final toggleTaskProvider = Provider((ref) {
  return ToggleTaskCompletion(ref.watch(taskRepositoryProvider));
});

final getTasksProvider = Provider((ref) {
  return GetTasks(ref.watch(taskRepositoryProvider));
});

final getTaskByIdProvider = Provider((ref) {
  return GetTaskById(ref.watch(taskRepositoryProvider));
});

final getCategoriesProvider = Provider((ref) {
  return GetCategories(ref.watch(categoryRepositoryProvider));
});

final createCategoryProvider = Provider((ref) {
  return CreateCategory(ref.watch(categoryRepositoryProvider));
});

final deleteCategoryProvider = Provider((ref) {
  return DeleteCategory(ref.watch(categoryRepositoryProvider));
});

final getTaskStatisticsProvider = Provider((ref) {
  return GetTaskStatistics(ref.watch(taskRepositoryProvider));
});

// ─── Theme Mode ───────────────────────────────────────────────────────────────

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final themeServiceAsync = ref.watch(themeServiceProvider);
  return ThemeModeNotifier(themeServiceAsync.valueOrNull);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._service) : super(_service?.themeMode ?? ThemeMode.system);

  ThemeService? _service;

  void bind(ThemeService service) {
    _service = service;
    state = service.themeMode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _service?.setThemeMode(mode);
  }
}
