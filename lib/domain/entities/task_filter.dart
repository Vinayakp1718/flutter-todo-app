/// Filter options for the task list.
enum TaskFilter {
  all('All'),
  pending('Pending'),
  completed('Completed'),
  highPriority('High Priority');

  const TaskFilter(this.label);
  final String label;
}
