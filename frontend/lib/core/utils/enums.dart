enum UserRole {
  admin,
  manager,
  employee,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.employee:
        return 'Employee';
    }
  }

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
      case 'owner':
        return UserRole.admin;
      case 'manager':
      case 'project_lead':
        return UserRole.manager;
      default:
        return UserRole.employee;
    }
  }
}
