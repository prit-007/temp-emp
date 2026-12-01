class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? departmentId;
  final String? managerId;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.departmentId,
    this.managerId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      departmentId: json['department_id'] as String?,
      managerId: json['manager_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'department_id': departmentId,
      'manager_id': managerId,
    };
  }
}
