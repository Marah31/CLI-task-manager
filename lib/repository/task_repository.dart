import '../models/Task.dart';
abstract class TaskRepository {
  Stream<List<Task>> get tasksStream;

  Future<void> addTask(Task task);
  Future<void> completeTask(int id);
  Future<void> deleteTask(int id);
  List<Task> getAllTasks();
  List<Task> filterByStatus(bool status);  

  Future<void> seedFakeTasks(int count, {int? seed});
  Future<void> dispose();
}