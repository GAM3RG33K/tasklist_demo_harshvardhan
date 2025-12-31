import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:tasklist_demo_harshvardhan/domain/repository_interfaces/task_repository.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_state.dart';

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository repository;

  TaskBloc(this.repository) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());

    final result = await repository.getTasks();

    result.fold((failure) => emit(TaskError(failure.message)), (tasks) {
      emit(TaskLoaded(tasks));
      repository.syncTasks().then((_) {
        add(LoadTasks());
      });
    });
  }

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    final result = await repository.addTask(event.task);

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => add(LoadTasks()),
    );
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    final result = await repository.updateTask(event.task);

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => add(LoadTasks()),
    );
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    final result = await repository.deleteTask(event.id);

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) => add(LoadTasks()),
    );
  }
}
