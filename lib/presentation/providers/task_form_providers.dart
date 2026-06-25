import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';
import 'dependency_providers.dart';
import 'task_providers.dart';

/// MVVM ViewModel for creating and editing tasks.
class TaskFormViewModel extends StateNotifier<AsyncValue<void>> {
  TaskFormViewModel(this._ref, {this.existingTask})
      : super(const AsyncValue.data(null));

  final Ref _ref;
  final Task? existingTask;

  bool get isEditing => existingTask != null;

  Future<bool> save({
    required String title,
    required String description,
    required TaskPriority priority,
    required String categoryId,
    DateTime? dueDate,
  }) async {
    if (title.trim().isEmpty) {
      state = AsyncValue.error(
        const ValidationFailure('Title is required.'),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncValue.loading();

    try {
      final now = DateTime.now();
      final task = existingTask != null
          ? existingTask!.copyWith(
              title: title.trim(),
              description: description.trim(),
              priority: priority,
              categoryId: categoryId,
              dueDate: dueDate,
              clearDueDate: dueDate == null,
              updatedAt: now,
            )
          : Task(
              id: const Uuid().v4(),
              title: title.trim(),
              description: description.trim(),
              isCompleted: false,
              priority: priority,
              categoryId: categoryId,
              createdAt: now,
              updatedAt: now,
              dueDate: dueDate,
            );

      if (isEditing) {
        await _ref.read(updateTaskProvider)(task);
      } else {
        await _ref.read(createTaskProvider)(task);
      }

      await _ref.read(notificationServiceProvider).cancelTaskReminder(task.id);
      if (dueDate != null && !task.isCompleted) {
        await _ref.read(notificationServiceProvider).scheduleTaskReminder(task);
      }

      _ref.read(taskListViewModelProvider.notifier).loadTasks();
      state = const AsyncValue.data(null);
      return true;
    } on Failure catch (failure, stackTrace) {
      state = AsyncValue.error(failure, stackTrace);
      return false;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }
}

final taskFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<TaskFormViewModel, AsyncValue<void>, Task?>((ref, task) {
  return TaskFormViewModel(ref, existingTask: task);
});

/// Provider for a single task by ID.
final taskDetailProvider =
    FutureProvider.autoDispose.family<Task?, String>((ref, id) async {
  return ref.read(getTaskByIdProvider)(id);
});

/// Categories list provider.
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  ref.watch(taskListViewModelProvider);
  return ref.read(getCategoriesProvider)();
});

/// MVVM ViewModel for settings (theme + custom categories).
class SettingsViewModel extends StateNotifier<AsyncValue<void>> {
  SettingsViewModel(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<bool> addCategory(String name, int colorValue, int iconCodePoint) async {
    if (name.trim().isEmpty) return false;

    state = const AsyncValue.loading();
    try {
      final category = Category(
        id: const Uuid().v4(),
        name: name.trim(),
        colorValue: colorValue,
        iconCodePoint: iconCodePoint,
      );
      await _ref.read(createCategoryProvider)(category);
      await _ref.read(taskListViewModelProvider.notifier).loadTasks();
      state = const AsyncValue.data(null);
      return true;
    } on Failure catch (failure, stackTrace) {
      state = AsyncValue.error(failure, stackTrace);
      return false;
    }
  }

  Future<void> deleteCategory(String id) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(deleteCategoryProvider)(id);
      await _ref.read(taskListViewModelProvider.notifier).loadTasks();
      state = const AsyncValue.data(null);
    } on Failure catch (failure, stackTrace) {
      state = AsyncValue.error(failure, stackTrace);
    }
  }
}

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, AsyncValue<void>>((ref) {
  return SettingsViewModel(ref);
});
