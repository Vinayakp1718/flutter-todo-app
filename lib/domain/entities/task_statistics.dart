/// Aggregated task statistics for dashboard display.
class TaskStatistics {
  const TaskStatistics({
    required this.total,
    required this.completed,
    required this.pending,
    required this.highPriority,
    required this.overdue,
  });

  final int total;
  final int completed;
  final int pending;
  final int highPriority;
  final int overdue;

  double get completionRate => total == 0 ? 0 : completed / total;
}
