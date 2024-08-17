class Task{
  final String id;
  final String title;
  final String description;
  final String status;
  final double progress;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.progress = 0.0,
  });

  Task copyWith({
    String? title,
    String? description,
    String? status,
    double? progress,
  }) {
    return Task(
      id: this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }

  @override
  List<Object?> get props => [id, title, description, status, progress];
}

class TaskColumn{
  final String id;
  final String name;
  final List<Task> tasks;

  const TaskColumn({
    required this.id,
    required this.name,
    this.tasks = const [],
  });

  TaskColumn copyWith({
    String? id,
    String? name,
    List<Task>? tasks,
  }) {
    return TaskColumn(
      id: id ?? this.id,
      name: name ?? this.name,
      tasks: tasks ?? this.tasks,
    );
  }

  @override
  List<Object?> get props => [id, name, tasks];
}
