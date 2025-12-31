import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:tasklist_demo_harshvardhan/domain/repository_interfaces/task_repository.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_state.dart';

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository repository;

  StreamSubscription<bool>? _syncStatusSubscription;

  TaskBloc(this.repository) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<SyncStatusChanged>(_onSyncStatusChanged);

    _syncStatusSubscription = repository.syncStatus.listen((isSyncing) {
      add(SyncStatusChanged(isSyncing));
    });

    on<RefreshTasks>(_onRefreshTasks);
    on<SearchTasks>(_onSearchTasks);
  }

  Future<void> _onSearchTasks(
    SearchTasks event,
    Emitter<TaskState> emit,
  ) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      emit(
        TaskLoaded(
          currentState.tasks,
          isSyncing: currentState.isSyncing,
          filterQuery: event.query,
        ),
      );
    }
  }

  Future<void> _onRefreshTasks(
    RefreshTasks event,
    Emitter<TaskState> emit,
  ) async {
    await repository.syncTasks();
    add(LoadTasks());
    event.completer.complete();
  }

  @override
  Future<void> close() {
    _syncStatusSubscription?.cancel();
    return super.close();
  }

  Future<void> _onSyncStatusChanged(
    SyncStatusChanged event,
    Emitter<TaskState> emit,
  ) async {
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      emit(
        TaskLoaded(
          currentState.tasks,
          isSyncing: event.isSyncing,
          filterQuery: currentState.filterQuery,
        ),
      );

      if (!event.isSyncing) {
        add(LoadTasks());
      }
    }
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    final isInitialLoad = state is! TaskLoaded;

    if (isInitialLoad) {
      emit(TaskLoading());
    }

    final result = await repository.getTasks();

    result.fold((failure) => emit(TaskError(failure.message)), (tasks) {
      final isSyncing = state is TaskLoaded
          ? (state as TaskLoaded).isSyncing
          : false;
      final filterQuery = state is TaskLoaded
          ? (state as TaskLoaded).filterQuery
          : '';

      emit(TaskLoaded(tasks, isSyncing: isSyncing, filterQuery: filterQuery));

      if (isInitialLoad) {
        repository.syncTasks().then((_) {
          add(LoadTasks());
        });
      }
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
