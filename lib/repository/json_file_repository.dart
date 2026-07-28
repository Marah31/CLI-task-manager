import 'task_repository.dart';
import 'dart:async';
import '../models/Task.dart';
import 'dart:math';
import 'dart:convert';
import 'dart:io';

class JsonFileTaskRepository implements TaskRepository {
  final String filePath;
  final List<Task> _tasks = [];
  final StreamController<List<Task>> _controller =
      StreamController<List<Task>>.broadcast();
      
  JsonFileTaskRepository({this.filePath = 'json_repository.json'});

  Future<void> loadTasks() async {
    final file = File(filePath);
    if (!await file.exists()) {
      await saveToFile();
    }

    try {
      final input = await file.readAsString();
      if (input.trim().isNotEmpty) {
        final Map<String, dynamic> decodedData = jsonDecode(input);
        final List tasksListJson = decodedData['tasks'] ?? [];

        _tasks.clear();
        for (var item in tasksListJson) {
          _tasks.add(Task.fromJson(item));
        }
      }
    } catch (e) {
      print('Error loading tasks from file: $e');
    }

    _controller.sink.add(List.from(_tasks));
  }

  Future<void> saveToFile() async {
    final file = File(filePath);
    final tasksData = _tasks.map((task) => task.toJson()).toList();
    final jsonContent = jsonEncode({'tasks': tasksData});
    await file.writeAsString(jsonContent);
  }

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
    await saveToFile();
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
    await saveToFile();
    _controller.sink.add(List.from(_tasks));
  }

  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((task) => task.ID == id);
    await saveToFile();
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
    
    await saveToFile();
    _controller.sink.add(List.from(_tasks));
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}