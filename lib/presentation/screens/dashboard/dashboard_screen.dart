import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/router/app_router.dart';
import '../../providers/task_providers.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/progress_indicator_widget.dart';
import '../../widgets/task_stats_card.dart';
import '../../widgets/task_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final taskState = ref.watch(taskListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: false,
      ),
      body: statsAsync.when(
        loading: () => const LoadingWidget(message: 'Loading dashboard...'),
        error: (error, _) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(dashboardStatsProvider),
        ),
        data: (stats) {
          if (stats.total == 0) {
            return EmptyStateWidget(
              icon: Icons.task_alt,
              title: 'No tasks yet',
              subtitle: 'Create your first task to see statistics here.',
              actionLabel: 'Go to Tasks',
              onAction: () => context.go(AppRoutes.tasks),
            );
          }

          final recentTasks = taskState.tasks.take(5).toList();
          final categoryMap = {
            for (final c in taskState.categories) c.id: c,
          };

          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(taskListViewModelProvider.notifier).loadTasks(isRefresh: true);
              ref.invalidate(dashboardStatsProvider);
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                context.isTablet ? 32 : 16,
                8,
                context.isTablet ? 32 : 16,
                100,
              ),
              children: [
                TaskStatsCard(stats: stats),
                const SizedBox(height: 16),
                ProgressIndicatorWidget(
                  progress: stats.completionRate,
                  label: '${stats.completed} of ${stats.total} tasks completed',
                ),
                const SizedBox(height: 24),
                Text(
                  'Recent Tasks',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...recentTasks.map(
                  (task) => TaskTile(
                    task: task,
                    category: categoryMap[task.categoryId],
                    onToggle: (_) => ref
                        .read(taskListViewModelProvider.notifier)
                        .toggleTask(task.id),
                    onTap: () => openTaskDetail(context, task),
                    onDismissed: () {},
                    enableDismiss: false,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
