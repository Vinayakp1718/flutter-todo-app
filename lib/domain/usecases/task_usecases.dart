import '../entities/task.dart';
import '../repositories/task_repository.dart';

class CreateTask {
  const CreateTask(this._repository);
  final TaskRepository _repository;

  Future<Task> call(Task task) => _repository.createTask(task);
}

class UpdateTask {
  const UpdateTask(this._repository);
  final TaskRepository _repository;

  Future<Task> call(Task task) => _repository.updateTask(task);
}

class DeleteTask {
  const DeleteTask(this._repository);
  final TaskRepository _repository;

  Future<void> call(String id) => _repository.deleteTask(id);
}

class ToggleTaskCompletion {
  const ToggleTaskCompletion(this._repository);
  final TaskRepository _repository;

  Future<Task> call(String id) => _repository.toggleCompletion(id);
}

class GetTasks {
  const GetTasks(this._repository);
  final TaskRepository _repository;

  Future<List<Task>> call() => _repository.getTasks();
}

class GetTaskById {
  const GetTaskById(this._repository);
  final TaskRepository _repository;

  Future<Task?> call(String id) => _repository.getTaskById(id);
}

class SearchTasks {
  const SearchTasks(this._repository);
  final TaskRepository _repository;

  Future<List<Task>> call(String query) => _repository.searchTasks(query);
}
