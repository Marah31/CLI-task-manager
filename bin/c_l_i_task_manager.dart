import 'dart:io';

import 'package:c_l_i_task_manager/repository/task_repository.dart';
import 'package:c_l_i_task_manager/repository/in_memory_repository.dart';
import 'package:c_l_i_task_manager/repository/json_file_repository.dart';
import 'package:c_l_i_task_manager/models/Task.dart';

void main(List<String> args) async {
  // final TaskRepository repository = InMemoryTaskRepository();
  final TaskRepository repository = JsonFileTaskRepository();

  repository.tasksStream.listen((tasks) {
    print(
      '\n==================== TASK LIST (${tasks.length}) ====================',
    );
    if (tasks.isEmpty) {
      print('No tasks found.');
    } else {
      for (var task in tasks) {
        final status = task.completionStatus ? '[X]' : '[ ]';
        print('$status ID: ${task.ID} | ${task.title} - ${task.description}');
      }
    }
    print('=============================================================\n');
  });

  if (repository is JsonFileTaskRepository) {
    await repository.loadTasks();
  }

  if (args.contains('--seed')) {
    await repository.seedFakeTasks(20, seed: 50);
  } else if (repository is InMemoryTaskRepository) {
    await repository.seedFakeTasks(20, seed: 50);
  }

  bool isRunning = true;
  while (isRunning) {
    print('Choose an option:');
    print('1. Add Task');
    print('2. Complete Task');
    print('3. Delete Task');
    print('4. Filter Completed Tasks');
    print('5. Filter Pending Tasks');
    print('6. Show All Tasks');
    print('7. Exit');
    stdout.write('> ');

    final input = stdin.readLineSync();

    switch (input?.trim()) {
      case '1':
        stdout.write('Enter Task Title: ');
        final title = stdin.readLineSync() ?? 'Untitled Task';

        stdout.write('Enter Task Description: ');
        final desc = stdin.readLineSync() ?? '';

        await repository.addTask(Task(ID: 0, title: title, description: desc));
        await Future.delayed(Duration.zero);
        break;

      case '2':
        stdout.write('Enter Task ID to complete: ');
        final id = int.tryParse(stdin.readLineSync() ?? '');
        if (id != null) {
          await repository.completeTask(id);
        } else {
          print('Invalid ID!');
        }
        break;

      case '3':
        stdout.write('Enter Task ID to delete: ');
        final id = int.tryParse(stdin.readLineSync() ?? '');
        if (id != null) {
          await repository.deleteTask(id);
        } else {
          print('Invalid ID!');
        }
        break;

      case '4':
        repository.filterByStatus(true);
        await Future.delayed(Duration.zero);
        break;

      case '5':
        repository.filterByStatus(false);
        await Future.delayed(Duration.zero);
        break;

      case '6':
        if (repository is JsonFileTaskRepository) {
          await repository.loadTasks();
        } else {
          repository.filterByStatus(false); 
        }
        break;

      case '7':
        print('Goodbye!');
        await repository.dispose();
        isRunning = false;
        break;

      default:
        print('Invalid option, try again.\n');
    }
  }
}

/**
 CLI task manager, pure Dart, no Flutter. 
 abstract class TaskRepository with InMemoryTaskRepository 
 and JsonFileTaskRepository implementations — both must be swappable in main.dart 
 by changing one line. 
 Support add/list/complete/delete/filter-by-status. 
 Expose a Stream<List<Task>> that the CLI listens to and re-renders on. 
 Include a --seed flag generating 20 fake tasks.
 */
