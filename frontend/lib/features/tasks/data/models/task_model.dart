class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assignedTo;
  final String createdBy;
  final String status;
  final String priority;
  final DateTime? deadline;
  final double estimatedHours;
  final double spentHours;
  final String category;
  final DateTime createdAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.assignedTo,
    required this.createdBy,
    this.status = 'todo',
    this.priority = 'medium',
    this.deadline,
    this.estimatedHours = 0,
    this.spentHours = 0,
    this.category = '',
    required this.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      assignedTo: json['assigned_to'] as String,
      createdBy: json['created_by'] as String,
      status: json['status'] as String,
      priority: json['priority'] as String? ?? 'medium',
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'] as String)
          : null,
      estimatedHours: (json['estimated_hours'] as num?)?.toDouble() ?? 0,
      spentHours: (json['spent_hours'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assigned_to': assignedTo,
      'created_by': createdBy,
      'status': status,
      'priority': priority,
      'deadline': deadline?.toIso8601String(),
      'estimated_hours': estimatedHours,
      'spent_hours': spentHours,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedTo,
    String? createdBy,
    String? status,
    String? priority,
    DateTime? deadline,
    double? estimatedHours,
    double? spentHours,
    String? category,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      spentHours: spentHours ?? this.spentHours,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
