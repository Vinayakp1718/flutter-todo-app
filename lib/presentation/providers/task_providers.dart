import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/entities/task_sort.dart';
import '../../domain/entities/task_statistics.dart';
import '../../utils/task_list_utils.dart';
import 'dependency_providers.dart';

/// State for the task list screen (MVVM ViewModel state).
class TaskListState {
  const TaskListState({
    this.tasks = const [],
    this.categories = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.searchQuery = '',
    this.filter = TaskFilter.all,
    this.sort = TaskSort.createdDate,
    this.selectedCategoryId,
    this.pendingDelete,
  });

  final List<Task> tasks;
  final List<Category> categories;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final String searchQuery;
  final TaskFilter filter;
  final TaskSort sort;
  final String? selectedCategoryId;
  final Task? pendingDelete;

  List<Task> get displayedTasks {
    var result = TaskListUtils.applyFilter(tasks, filter);
    result = TaskListUtils.applySearch(result, searchQuery);
    if (selectedCategoryId != null) {
      result = result.where((t) => t.categoryId == selectedCategoryId).toList();
    }
    return TaskListUtils.applySort(result, sort);
  }

  TaskListState copyWith({
    List<Task>? tasks,
    List<Category>? categories,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    String? searchQuery,
    TaskFilter? filter,
    TaskSort? sort,
    String? selectedCategoryId,
    Task? pendingDelete,
    bool clearPendingDelete = false,
    bool clearError = false,
    bool clearCategory = false,
  }) {
    return TaskListState(
      tasks: tasks ?? this.tasks,
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      selectedCategoryId:
          clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      pendingDelete:
          clearPendingDelete ? null : (pendingDelete ?? this.pendingDelete),
    );
  }
}

/// MVVM ViewModel for task list operations.
class TaskListViewModel extends StateNotifier<TaskListState> {
  TaskListViewModel(this._ref) : super(const TaskListState()) {
    loadTasks();
  }

  final Ref _ref;

  Future<void> loadTasks({bool isRefresh = false}) async {
    state = state.copyWith(
      isLoading: !isRefresh && state.tasks.isEmpty,
      isRefreshing: isRefresh,
      clearError: true,
    );

    try {
      final tasks = await _ref.read(getTasksProvider)();
      final categories = await _ref.read(getCategoriesProvider)();
      state = state.copyWith(
        tasks: tasks,
        categories: categories,
        isLoading: false,
        isRefreshing: false,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: failure.message,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void setSort(TaskSort sort) {
    state = state.copyWith(sort: sort);
  }

  void setCategoryFilter(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategoryId: categoryId);
    }
  }

  Future<void> toggleTask(String id) async {
    try {
      final updated = await _ref.read(toggleTaskProvider)(id);
      if (updated.isCompleted) {
        await _ref.read(notificationServiceProvider).cancelTaskReminder(id);
      } else if (updated.dueDate != null) {
        await _ref
            .read(notificationServiceProvider)
            .scheduleTaskReminder(updated);
      }
      await loadTasks();
    } on Failure catch (failure) {
      state = state.copyWith(errorMessage: failure.message);
    }
  }

  Future<void> deleteTaskWithUndo(Task task) async {
    state = state.copyWith(pendingDelete: task);
    try {
      await _ref.read(deleteTaskProvider)(task.id);
      await _ref.read(notificationServiceProvider).cancelTaskReminder(task.id);
      await loadTasks();
    } on Failure catch (failure) {
      state = state.copyWith(errorMessage: failure.message, clearPendingDelete: true);
    }
  }

  Future<void> undoDelete() async {
    final task = state.pendingDelete;
    if (task == null) return;

    try {
      await _ref.read(createTaskProvider)(task);
      if (task.dueDate != null && !task.isCompleted) {
        await _ref.read(notificationServiceProvider).scheduleTaskReminder(task);
      }
      state = state.copyWith(clearPendingDelete: true);
      await loadTasks();
    } on Failure catch (failure) {
      state = state.copyWith(errorMessage: failure.message);
    }
  }

  void clearPendingDelete() {
    state = state.copyWith(clearPendingDelete: true);
  }
}

final taskListViewModelProvider =
    StateNotifierProvider<TaskListViewModel, TaskListState>((ref) {
  return TaskListViewModel(ref);
});

/// Dashboard statistics provider.
final dashboardStatsProvider = FutureProvider<TaskStatistics>((ref) async {
  ref.watch(taskListViewModelProvider);
  return ref.read(getTaskStatisticsProvider)();
});
