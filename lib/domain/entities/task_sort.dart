/// Sort options for the task list.
enum TaskSort {
  dueDate('Due Date'),
  priority('Priority'),
  createdDate('Created Date');

  const TaskSort(this.label);
  final String label;
}
