import 'package:hive_flutter/hive_flutter.dart';
import 'package:equatable/equatable.dart';
import 'package:tasklist_demo_harshvardhan/domain/entities/task.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends Equatable {
  @HiveField(0)
  final int? id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final bool isCompleted;
  @HiveField(3)
  final bool isSynced;

  const TaskModel({
    required this.title,
    this.id,
    this.isCompleted = false,
    this.isSynced = false,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      isCompleted: json['completed'] ?? false,
      isSynced: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'completed': isCompleted};
  }

  TaskModel copyWithModel({
    int? id,
    String? title,
    bool? isCompleted,
    bool? isSynced,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      isCompleted: task.isCompleted,
      isSynced: task.isSynced,
    );
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      isCompleted: isCompleted,
      isSynced: isSynced,
    );
  }

  @override
  List<Object?> get props => [id, title, isCompleted, isSynced];
}
