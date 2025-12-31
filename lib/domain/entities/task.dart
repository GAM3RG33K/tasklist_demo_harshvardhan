import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final int? id;
  final String title;
  final bool isCompleted;
  final bool isSynced;

  const Task({
    required this.title,
    this.id,
    this.isCompleted = false,
    this.isSynced = false,
  });

  Task copyWith({int? id, String? title, bool? isCompleted, bool? isSynced}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  List<Object?> get props => [id, title, isCompleted, isSynced];
}
