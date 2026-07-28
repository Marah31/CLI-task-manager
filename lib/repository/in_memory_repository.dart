import 'task_repository.dart';
import '../models/Task.dart';
import 'dart:async';
import 'dart:math';

class InMemoryTaskRepository implements TaskRepository {
  final List<Task> _tasks = [];
  final StreamController<List<Task>> _controller = StreamController<List<Task>>.broadcast();
  
  @override
  Stream<List<Task>> get tasksStream => _controller.stream;
  
  @override
  Future<void> addTask(Task task) async {
    final nextId = _tasks.isEmpty 
      ? 1 
      : _tasks.map((t) => t.ID).reduce(max) + 1;

    final newTask = Task(
      ID: nextId,
      title: task.title,
      description: task.description,
      completionStatus: task.completionStatus,
    );
    _tasks.add(newTask);
    _controller.sink.add(List.from(_tasks));
  }

  @override
  List<Task> getAllTasks() {
    return List.from(_tasks);
  }

  @override
  Future<void> completeTask(int id) async {
    for (var task in _tasks) {
      if (task.ID == id) {
        task.completionStatus = true;
        break;
      }
    }
    _controller.sink.add(List.from(_tasks));
  }
  
  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((task) => task.ID == id);
    _controller.sink.add(List.from(_tasks));
  }

  @override
  List<Task> filterByStatus(bool status) {
    List<Task> result;

    if (status == true) {
      result = _tasks.where((task) => task.completionStatus).toList();
    } else {
      result = _tasks.where((task) => !task.completionStatus).toList();
    }
    _controller.sink.add(result);
    return result;
  }
  
  @override
  Future<void> seedFakeTasks(int count, {int? seed}) async {
    final random = Random(seed);
    _tasks.clear(); 

    for (int i = 1; i <= count; i++) {
      final fakeTask = Task(
        ID: i,
        title: 'Task #$i',
        description: 'Description for generated task #$i',
        completionStatus: random.nextBool(), 
      );
      _tasks.add(fakeTask);
    }
    _controller.sink.add(List.from(_tasks));
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}