import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/task.dart';
import '../../providers/task_providers.dart';
import '../../widgets/category_filter_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/filter_chip_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/task_search_bar.dart';
import '../../widgets/task_tile.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showUndoSnackBar() {
    final pending = ref.read(taskListViewModelProvider).pendingDelete;
    if (pending == null) return;

    context.showSnack(
      'Task "${pending.title}" deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          ref.read(taskListViewModelProvider.notifier).undoDelete();
        },
      ),
    );

    Future.delayed(AppConstants.undoDeleteDuration, () {
      ref.read(taskListViewModelProvider.notifier).clearPendingDelete();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskListViewModelProvider);
    final viewModel = ref.read(taskListViewModelProvider.notifier);
    final categoryMap = {for (final c in state.categories) c.id: c};
    final tasks = state.displayedTasks;

    ref.listen<TaskListState>(taskListViewModelProvider, (previous, next) {
      if (next.pendingDelete != null &&
          previous?.pendingDelete?.id != next.pendingDelete?.id) {
        _showUndoSnackBar();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          SortMenuButton(
            selectedSort: state.sort,
            onSortChanged: viewModel.setSort,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TaskSearchBar(
            controller: _searchController,
            onChanged: viewModel.setSearchQuery,
          ),
          FilterChipBar(
            selectedFilter: state.filter,
            onFilterChanged: viewModel.setFilter,
          ),
          CategoryFilterBar(
            categories: state.categories,
            selectedCategoryId: state.selectedCategoryId,
            onCategorySelected: viewModel.setCategoryFilter,
          ),
          Expanded(
            child: _buildBody(context, state, tasks, categoryMap, viewModel),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TaskListState state,
    List<Task> tasks,
    Map<String, Category> categoryMap,
    TaskListViewModel viewModel,
  ) {
    if (state.isLoading) {
      return const LoadingWidget(message: 'Loading tasks...');
    }

    if (state.errorMessage != null && state.tasks.isEmpty) {
      return ErrorDisplayWidget(
        message: state.errorMessage!,
        onRetry: viewModel.loadTasks,
      );
    }

    if (tasks.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.task_outlined,
        title: 'No tasks found',
        subtitle: state.searchQuery.isNotEmpty
            ? 'Try a different search term or filter.'
            : 'Tap + New Task to create one.',
        actionLabel: 'Create Task',
        onAction: () => openTaskCreate(context),
      );
    }

    return RefreshIndicator(
      onRefresh: () => viewModel.loadTasks(isRefresh: true),
      child: ListView.builder(
        padding: EdgeInsets.only(
          bottom: 100,
          left: context.isTablet ? 16 : 0,
          right: context.isTablet ? 16 : 0,
        ),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskTile(
            task: task,
            category: categoryMap[task.categoryId],
            onToggle: (_) => viewModel.toggleTask(task.id),
            onTap: () => openTaskDetail(context, task),
            onDismissed: () => viewModel.deleteTaskWithUndo(task),
          );
        },
      ),
    );
  }
}
