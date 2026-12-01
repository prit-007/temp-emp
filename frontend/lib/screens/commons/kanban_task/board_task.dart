class Task {
  String? id; // Firebase document ID
  String title;
  String description;
  DateTime createdAt;
  DateTime modifiedAt;
  String assignedTo;
  String assignedBy;
  String status; // E.g., 'TODO', 'IN_PROGRESS', 'REVIEW', 'DONE'
  Duration timeLimit; // Duration allowed for the task
  // Add more fields if necessary

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.modifiedAt,
    required this.assignedTo,
    required this.assignedBy,
    required this.status,
    required this.timeLimit,
  });

  factory Task.fromMap(Map<String, dynamic> map, String documentId) {
    return Task(
      id: documentId,
      title: map['title'],
      description: map['description'],
      createdAt: (map['createdAt']).toDate(),
      modifiedAt: (map['modifiedAt']).toDate(),
      assignedTo: map['assignedTo'],
      assignedBy: map['assignedBy'],
      status: map['status'],
      timeLimit: Duration(seconds: map['timeLimit']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': createdAt,
      'modifiedAt': modifiedAt,
      'assignedTo': assignedTo,
      'assignedBy': assignedBy,
      'status': status,
      'timeLimit': timeLimit.inSeconds,
    };
  }
}
