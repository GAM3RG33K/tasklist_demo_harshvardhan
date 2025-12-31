import 'package:hive_flutter/hive_flutter.dart';

import 'package:tasklist_demo_harshvardhan/data/models/task_model.dart';
import 'package:injectable/injectable.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getLastTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> addTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(int id);
}

@LazySingleton(as: TaskLocalDataSource)
class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Box<TaskModel> taskBox;

  TaskLocalDataSourceImpl(this.taskBox);

  @override
  Future<List<TaskModel>> getLastTasks() async {
    return taskBox.values.toList();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    await taskBox.clear();
    for (var task in tasks) {
      if (task.id != null) {
        await taskBox.put(task.id, task);
      } else {
        await taskBox.add(task);
      }
    }
  }

  @override
  Future<void> addTask(TaskModel task) async {
    if (task.id != null) {
      await taskBox.put(task.id, task);
    } else {
      await taskBox.add(task);
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    if (task.id != null && taskBox.containsKey(task.id)) {
      await taskBox.put(task.id, task);
    } else {
      await taskBox.put(task.id, task);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    await taskBox.delete(id);
  }
}
