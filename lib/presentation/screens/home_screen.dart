import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tasklist_demo_harshvardhan/domain/entities/task.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_bloc.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_state.dart';
import 'package:tasklist_demo_harshvardhan/presentation/widgets/add_task_dialog.dart';
import 'package:tasklist_demo_harshvardhan/presentation/widgets/task_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showAddTaskDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const AddTaskDialog(),
    );

    if (result != null && context.mounted) {
      context.read<TaskBloc>().add(AddTask(Task(title: result)));
    }
  }

  void _confirmDelete(BuildContext context, Task task) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Delete "${task.title}"?'),
        action: SnackBarAction(
          label: 'Delete',
          onPressed: () {
            if (task.id != null) {
              context.read<TaskBloc>().add(DeleteTask(task.id!));
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              final isSyncing = state is TaskLoaded && state.isSyncing;
              return SliverAppBar(
                pinned: true,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSyncing)
                      Container(
                        color: theme.colorScheme.primaryContainer,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Syncing...',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(right: 16),
                              width: 8,
                              height: 8,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Text('Tasks'),
                  ],
                ),
                centerTitle: false,
              );
            },
          ),
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskLoading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is TaskError) {
                return SliverFillRemaining(
                  child: Center(child: Text(state.message)),
                );
              } else if (state is TaskLoaded) {
                final tasks = state.tasks;

                if (tasks.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.task_alt,
                            size: 64,
                            color: theme.colorScheme.primaryContainer,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'All requests completed',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final task = tasks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TaskCard(
                          task: task,
                          onTap: () {
                            context.read<TaskBloc>().add(
                              UpdateTask(
                                task.copyWith(isCompleted: !task.isCompleted),
                              ),
                            );
                          },
                          onDelete: () => _confirmDelete(context, task),
                          onCheckboxChanged: (value) {
                            context.read<TaskBloc>().add(
                              UpdateTask(task.copyWith(isCompleted: value)),
                            );
                          },
                        ),
                      );
                    }, childCount: tasks.length),
                  ),
                );
              }
              return const SliverToBoxAdapter();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
