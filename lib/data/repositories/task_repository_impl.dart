import 'dart:async';
import 'package:dartz/dartz.dart' hide Task;
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'package:tasklist_demo_harshvardhan/core/exceptions/exceptions.dart';
import 'package:tasklist_demo_harshvardhan/core/exceptions/failure.dart';
import 'package:tasklist_demo_harshvardhan/domain/entities/task.dart';
import 'package:tasklist_demo_harshvardhan/domain/repository_interfaces/task_repository.dart';
import 'package:tasklist_demo_harshvardhan/data/datasources/task_local_data_source.dart';
import 'package:tasklist_demo_harshvardhan/data/datasources/task_remote_data_source.dart';
import 'package:tasklist_demo_harshvardhan/data/models/task_model.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;
  final InternetConnectionChecker connectionChecker;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.connectionChecker,
  });

  final _syncStatusController = StreamController<bool>.broadcast();

  @override
  Stream<bool> get syncStatus => _syncStatusController.stream;

  @override
  Future<Either<Failure, List<Task>>> getTasks() async {
    try {
      final localTasks = await localDataSource.getLastTasks();
      localTasks.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return Right(localTasks.map((model) => model.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> addTask(Task task) async {
    final id = task.id ?? (DateTime.now().millisecondsSinceEpoch & 0xFFFFFFFF);
    final taskModel = TaskModel.fromEntity(
      task,
    ).copyWithModel(id: id, isSynced: false);

    try {
      await localDataSource.addTask(taskModel);
      _syncAddTask(taskModel);
      return Right(taskModel.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  void _syncAddTask(TaskModel taskModel) async {
    _syncStatusController.add(true);
    try {
      await remoteDataSource.addTask(taskModel);
      await localDataSource.updateTask(taskModel.copyWithModel(isSynced: true));
    } catch (_) {}
    _syncStatusController.add(false);
  }

  @override
  Future<Either<Failure, Task>> updateTask(Task task) async {
    final taskModel = TaskModel.fromEntity(task).copyWithModel(isSynced: false);

    try {
      await localDataSource.updateTask(taskModel);
      _syncUpdateTask(taskModel);
      return Right(taskModel.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  void _syncUpdateTask(TaskModel taskModel) async {
    _syncStatusController.add(true);
    try {
      final remoteTask = await remoteDataSource.updateTask(taskModel);
      await localDataSource.updateTask(remoteTask);
    } catch (_) {}
    _syncStatusController.add(false);
  }

  @override
  Future<Either<Failure, void>> deleteTask(int id) async {
    try {
      await localDataSource.deleteTask(id);
      _syncDeleteTask(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  void _syncDeleteTask(int id) async {
    _syncStatusController.add(true);
    try {
      await remoteDataSource.deleteTask(id);
    } catch (_) {}
    _syncStatusController.add(false);
  }

  @override
  Future<Either<Failure, void>> syncTasks() async {
    if (!await connectionChecker.hasConnection) {
      return const Left(ServerFailure("No Internet Connection"));
    }

    try {
      final localTasks = await localDataSource.getLastTasks();

      for (var task in localTasks) {
        if (!task.isSynced) {
          try {
            await remoteDataSource.addTask(task);
            await localDataSource.updateTask(
              task.copyWithModel(isSynced: true),
            );
          } catch (_) {}
        }
      }

      final remoteTasks = await remoteDataSource.getTasks();
      final currentLocalTasks = await localDataSource.getLastTasks();
      final localIds = currentLocalTasks.map((e) => e.id).toSet();

      for (var remoteTask in remoteTasks) {
        if (!localIds.contains(remoteTask.id)) {
          await localDataSource.updateTask(
            remoteTask.copyWithModel(isSynced: true),
          );
        }
      }

      _syncStatusController.add(false);
      return const Right(null);
    } on ServerException catch (e) {
      _syncStatusController.add(false);
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      _syncStatusController.add(false);
      return Left(CacheFailure(e.message));
    }
  }
}
