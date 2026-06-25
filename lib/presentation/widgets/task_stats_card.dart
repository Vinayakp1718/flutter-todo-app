import 'package:flutter/material.dart';

import '../../domain/entities/task_statistics.dart';

class TaskStatsCard extends StatelessWidget {
  const TaskStatsCard({super.key, required this.stats});

  final TaskStatistics stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatItem(
                  label: 'Total',
                  value: '${stats.total}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatItem(
                  label: 'Pending',
                  value: '${stats.pending}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatItem(
                  label: 'Done',
                  value: '${stats.completed}',
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatItem(
                  label: 'High Priority',
                  value: '${stats.highPriority}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatItem(
                  label: 'Overdue',
                  value: '${stats.overdue}',
                  color: stats.overdue > 0 ? scheme.error : scheme.onPrimaryContainer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12)),
        ],
      ),
    );
  }
}
