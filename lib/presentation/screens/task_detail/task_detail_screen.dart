import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/datetime_extensions.dart';
import '../../../core/extensions/priority_extensions.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/category.dart';
import '../../../utils/category_ui.dart';
import '../../providers/dependency_providers.dart';
import '../../providers/task_form_providers.dart';
import '../../providers/task_providers.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailProvider(taskId));
    final categories = ref.watch(taskListViewModelProvider).categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openTaskEdit(context, taskId),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final task = await ref.read(getTaskByIdProvider)(taskId);
              if (task != null && context.mounted) {
                await ref
                    .read(taskListViewModelProvider.notifier)
                    .deleteTaskWithUndo(task);
                if (context.mounted) context.go(AppRoutes.tasks);
              }
            },
          ),
        ],
      ),
      body: taskAsync.when(
        loading: () => const LoadingWidget(),
        error: (error, _) => ErrorDisplayWidget(message: error.toString()),
        data: (task) {
          if (task == null) {
            return const ErrorDisplayWidget(message: 'Task not found.');
          }

          Category? category;
          for (final c in categories) {
            if (c.id == task.categoryId) {
              category = c;
              break;
            }
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(context.isTablet ? 32 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: task.isCompleted,
                      onChanged: (_) => ref
                          .read(taskListViewModelProvider.notifier)
                          .toggleTask(task.id),
                    ),
                    Expanded(
                      child: Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (task.description.isNotEmpty) ...[
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(task.description),
                  const SizedBox(height: 20),
                ],
                _DetailRow(
                  icon: Icons.flag_outlined,
                  label: 'Priority',
                  value: task.priority.label,
                  valueColor: task.priority.color(context),
                ),
                if (category != null)
                  _DetailRow(
                    icon: CategoryUi.icon(category),
                    label: 'Category',
                    value: category.name,
                  ),
                if (task.dueDate != null)
                  _DetailRow(
                    icon: Icons.schedule,
                    label: 'Due Date',
                    value: task.dueDate!.formattedDateTime,
                  ),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Created',
                  value: task.createdAt.formattedDateTime,
                ),
                _DetailRow(
                  icon: Icons.update,
                  label: 'Last Updated',
                  value: task.updatedAt.formattedDateTime,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }
}
