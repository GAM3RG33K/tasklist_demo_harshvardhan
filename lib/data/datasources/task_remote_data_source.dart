import 'package:dio/dio.dart';
import 'package:tasklist_demo_harshvardhan/core/exceptions/exceptions.dart';
import 'package:tasklist_demo_harshvardhan/data/models/task_model.dart';
import 'package:injectable/injectable.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks();
  Future<TaskModel> addTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(int id);
}

@LazySingleton(as: TaskRemoteDataSource)
class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final Dio client;

  TaskRemoteDataSourceImpl(this.client);

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final response = await client.get(
        'https://jsonplaceholder.typicode.com/todos',
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .take(20)
            .map((e) => TaskModel.fromJson(e))
            .toList();
      } else {
        throw ServerException();
      }
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<TaskModel> addTask(TaskModel task) async {
    try {
      final response = await client.post(
        'https://jsonplaceholder.typicode.com/todos',
        data: task.toJson(),
      );

      if (response.statusCode == 201) {
        return TaskModel.fromJson(response.data);
      } else {
        throw ServerException();
      }
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    // Mock API simulation: IDs > 200 are local-only and don't exist on the server.
    // We return the task immediately to simulate a successful sync.
    if (task.id != null && task.id! > 200) {
      return task.copyWithModel(isSynced: true);
    }

    try {
      final response = await client.put(
        'https://jsonplaceholder.typicode.com/todos/${task.id}',
        data: task.toJson(),
      );

      if (response.statusCode == 200) {
        return TaskModel.fromJson(response.data);
      } else {
        throw ServerException();
      }
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    // Mock API simulation: IDs > 200 are local-only.
    if (id > 200) return;

    try {
      final response = await client.delete(
        'https://jsonplaceholder.typicode.com/todos/$id',
      );

      if (response.statusCode != 200) {
        throw ServerException();
      }
    } catch (e) {
      throw ServerException();
    }
  }
}
