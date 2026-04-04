import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';

void main() {
  group('User Model', () {
    test('should create User from JSON', () {
      final json = {
        'id': 'emp-001',
        'name': 'John Doe',
        'email': 'john@example.com',
        'role': 'employee',
        'department_id': 'dept-001',
        'manager_id': 'mgr-001',
      };

      final user = User.fromJson(json);

      expect(user.id, 'emp-001');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.role, 'employee');
      expect(user.departmentId, 'dept-001');
      expect(user.managerId, 'mgr-001');
    });

    test('should convert User to JSON', () {
      final user = User(
        id: 'emp-001',
        name: 'John Doe',
        email: 'john@example.com',
        role: 'employee',
        departmentId: 'dept-001',
        managerId: 'mgr-001',
      );

      final json = user.toJson();

      expect(json['id'], 'emp-001');
      expect(json['name'], 'John Doe');
      expect(json['email'], 'john@example.com');
      expect(json['role'], 'employee');
    });

    test('should handle null optional fields', () {
      final json = {
        'id': 'emp-002',
        'name': 'Jane Smith',
        'email': 'jane@example.com',
        'role': 'admin',
      };

      final user = User.fromJson(json);

      expect(user.departmentId, isNull);
      expect(user.managerId, isNull);
    });
  });
}
