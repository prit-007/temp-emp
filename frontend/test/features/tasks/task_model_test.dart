import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/features/tasks/data/models/task_model.dart';

void main() {
  group('TaskModel', () {
    test('should create from JSON', () {
      final json = {
        'id': 'task-001',
        'title': 'Fix login bug',
        'description': 'Users cannot login with special characters',
        'assigned_to': 'emp-001',
        'created_by': 'mgr-001',
        'status': 'in_progress',
        'priority': 'high',
        'deadline': '2026-04-10T00:00:00Z',
        'estimated_hours': 4.0,
        'spent_hours': 2.0,
        'category': 'bug',
        'created_at': '2026-04-01T10:00:00Z',
      };

      final task = TaskModel.fromJson(json);

      expect(task.id, 'task-001');
      expect(task.title, 'Fix login bug');
      expect(task.status, 'in_progress');
      expect(task.priority, 'high');
      expect(task.estimatedHours, 4.0);
      expect(task.spentHours, 2.0);
    });

    test('should handle optional fields', () {
      final json = {
        'id': 'task-002',
        'title': 'Simple task',
        'assigned_to': 'emp-002',
        'created_by': 'mgr-001',
        'status': 'todo',
        'priority': 'medium',
        'spent_hours': 0.0,
      };

      final task = TaskModel.fromJson(json);

      expect(task.deadline, isNull);
      expect(task.estimatedHours, 0.0);
      expect(task.category, '');
    });

    test('should convert to JSON', () {
      final task = TaskModel(
        id: 'task-003',
        title: 'Test task',
        assignedTo: 'emp-003',
        createdBy: 'mgr-001',
        status: 'todo',
        priority: 'low',
        spentHours: 0.0,
        createdAt: DateTime(2026, 4, 1),
      );

      final json = task.toJson();

      expect(json['id'], 'task-003');
      expect(json['title'], 'Test task');
      expect(json['status'], 'todo');
    });
  });
}
