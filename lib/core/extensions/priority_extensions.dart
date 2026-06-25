import 'package:flutter/material.dart';

import '../../domain/entities/task_priority.dart';

extension TaskPriorityExtensions on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  Color color(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (this) {
      case TaskPriority.low:
        return scheme.tertiary;
      case TaskPriority.medium:
        return scheme.primary;
      case TaskPriority.high:
        return scheme.error;
    }
  }

  int get sortWeight {
    switch (this) {
      case TaskPriority.high:
        return 3;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 1;
    }
  }
}
