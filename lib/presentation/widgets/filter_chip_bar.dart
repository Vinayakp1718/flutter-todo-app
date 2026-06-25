import 'package:flutter/material.dart';

import '../../domain/entities/task_filter.dart';
import '../../domain/entities/task_sort.dart';

class FilterChipBar extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final TaskFilter selectedFilter;
  final ValueChanged<TaskFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: TaskFilter.values.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter.label),
              selected: selectedFilter == filter,
              onSelected: (_) => onFilterChanged(filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SortMenuButton extends StatelessWidget {
  const SortMenuButton({
    super.key,
    required this.selectedSort,
    required this.onSortChanged,
  });

  final TaskSort selectedSort;
  final ValueChanged<TaskSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TaskSort>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort tasks',
      initialValue: selectedSort,
      onSelected: onSortChanged,
      itemBuilder: (context) => TaskSort.values
          .map(
            (sort) => PopupMenuItem(
              value: sort,
              child: Row(
                children: [
                  if (sort == selectedSort)
                    Icon(Icons.check, size: 18, color: Theme.of(context).colorScheme.primary)
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: 8),
                  Text(sort.label),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
