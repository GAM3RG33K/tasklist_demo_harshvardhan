import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:tasklist_demo_harshvardhan/domain/entities/task.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object> get props => [];
}

class LoadTasks extends TaskEvent {}

class AddTask extends TaskEvent {
  final Task task;
  const AddTask(this.task);

  @override
  List<Object> get props => [task];
}

class UpdateTask extends TaskEvent {
  final Task task;
  const UpdateTask(this.task);

  @override
  List<Object> get props => [task];
}

class DeleteTask extends TaskEvent {
  final int id;
  const DeleteTask(this.id);

  @override
  List<Object> get props => [id];
}

class SyncStatusChanged extends TaskEvent {
  final bool isSyncing;
  const SyncStatusChanged(this.isSyncing);

  @override
  List<Object> get props => [isSyncing];
}

class RefreshTasks extends TaskEvent {
  final Completer<void> completer;
  const RefreshTasks(this.completer);

  @override
  List<Object> get props => [completer];
}

class SearchTasks extends TaskEvent {
  final String query;
  const SearchTasks(this.query);

  @override
  List<Object> get props => [query];
}

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<Task> tasks;
  final bool isSyncing;
  final String filterQuery;

  const TaskLoaded(this.tasks, {this.isSyncing = false, this.filterQuery = ''});

  List<Task> get filteredTasks {
    if (filterQuery.isEmpty) return tasks;
    return tasks
        .where(
          (task) =>
              task.title.toLowerCase().contains(filterQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  List<Object> get props => [tasks, isSyncing, filterQuery];
}

class TaskError extends TaskState {
  final String message;
  const TaskError(this.message);

  @override
  List<Object> get props => [message];
}
