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

  @override
  Future<Either<Failure, List<Task>>> getTasks() async {
    try {
      final localTasks = await localDataSource.getLastTasks();
      return Right(localTasks.map((model) => model.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> addTask(Task task) async {
    final taskModel = TaskModel.fromEntity(task).copyWithModel(isSynced: false);

    try {
      await localDataSource.addTask(taskModel);

      if (await connectionChecker.hasConnection) {
        try {
          final remoteTask = await remoteDataSource.addTask(taskModel);
          await localDataSource.updateTask(remoteTask);
          return Right(remoteTask.toEntity());
        } catch (e) {
          return Right(taskModel.toEntity());
        }
      } else {
        return Right(taskModel.toEntity());
      }
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> updateTask(Task task) async {
    final taskModel = TaskModel.fromEntity(task).copyWithModel(isSynced: false);

    try {
      await localDataSource.updateTask(taskModel);

      if (await connectionChecker.hasConnection) {
        try {
          final remoteTask = await remoteDataSource.updateTask(taskModel);
          await localDataSource.updateTask(remoteTask);
          return Right(remoteTask.toEntity());
        } catch (e) {
          return Right(taskModel.toEntity());
        }
      }
      return Right(taskModel.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(int id) async {
    try {
      await localDataSource.deleteTask(id);

      if (await connectionChecker.hasConnection) {
        try {
          await remoteDataSource.deleteTask(id);
        } catch (e) {
          return const Right(null);
        }
      }
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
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

      await localDataSource.cacheTasks(remoteTasks);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
