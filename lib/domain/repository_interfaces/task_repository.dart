import 'package:dartz/dartz.dart' hide Task;
import 'package:tasklist_demo_harshvardhan/domain/entities/task.dart';
import 'package:tasklist_demo_harshvardhan/core/exceptions/failure.dart';

abstract class TaskRepository {
  Stream<bool> get syncStatus;
  Future<Either<Failure, List<Task>>> getTasks();
  Future<Either<Failure, Task>> addTask(Task task);
  Future<Either<Failure, Task>> updateTask(Task task);
  Future<Either<Failure, void>> deleteTask(int id);
  Future<Either<Failure, void>> syncTasks();
}
