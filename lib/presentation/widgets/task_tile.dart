import 'package:flutter/material.dart';

import '../../core/extensions/datetime_extensions.dart';
import '../../core/extensions/priority_extensions.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/task.dart';
import '../../utils/category_ui.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.category,
    required this.onToggle,
    required this.onTap,
    required this.onDismissed,
    this.enableDismiss = true,
  });

  final Task task;
  final Category? category;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDismissed;
  final bool enableDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isOverdue = task.dueDate != null &&
        !task.isCompleted &&
        task.dueDate!.isBefore(DateTime.now());

    return Dismissible(
      key: ValueKey(task.id),
      direction: enableDismiss ? DismissDirection.endToStart : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDismissed(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Checkbox(value: task.isCompleted, onChanged: onToggle),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      if (task.description.isNotEmpty)
                        Text(
                          task.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _ChipLabel(
                            icon: Icons.flag_outlined,
                            label: task.priority.label,
                            color: task.priority.color(context),
                          ),
                          if (category != null)
                            _ChipLabel(
                              icon: CategoryUi.icon(category!),
                              label: category!.name,
                              color: Color(category!.colorValue),
                            ),
                          if (task.dueDate != null)
                            _ChipLabel(
                              icon: Icons.schedule,
                              label: task.dueDate!.relativeLabel,
                              color: isOverdue ? scheme.error : scheme.outline,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipLabel extends StatelessWidget {
  _ChipLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
