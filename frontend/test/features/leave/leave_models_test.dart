import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_request.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_balance.dart';

void main() {
  group('LeaveRequest Model', () {
    test('should create from JSON', () {
      final json = {
        'id': 'leave-001',
        'employee_id': 'emp-001',
        'leave_type_id': 'type-001',
        'start_date': '2026-04-05T00:00:00Z',
        'end_date': '2026-04-07T00:00:00Z',
        'days_requested': 3.0,
        'reason': 'Personal work',
        'status': 'pending',
        'created_at': '2026-04-01T10:00:00Z',
      };

      final request = LeaveRequest.fromJson(json);

      expect(request.id, 'leave-001');
      expect(request.employeeId, 'emp-001');
      expect(request.daysRequested, 3.0);
      expect(request.status, 'pending');
      expect(request.reason, 'Personal work');
    });

    test('should handle approved request with approver', () {
      final json = {
        'id': 'leave-002',
        'employee_id': 'emp-001',
        'leave_type_id': 'type-001',
        'start_date': '2026-04-10T00:00:00Z',
        'end_date': '2026-04-11T00:00:00Z',
        'days_requested': 2.0,
        'status': 'approved',
        'approved_by': 'mgr-001',
        'approved_at': '2026-04-08T14:00:00Z',
        'created_at': '2026-04-01T10:00:00Z',
      };

      final request = LeaveRequest.fromJson(json);

      expect(request.status, 'approved');
      expect(request.approvedBy, 'mgr-001');
      expect(request.approvedAt, isNotNull);
    });
  });

  group('LeaveBalance Model', () {
    test('should calculate available balance', () {
      final balance = LeaveBalance(
        id: 'bal-001',
        leaveTypeName: 'Casual',
        totalAvailable: 12.0,
        used: 3.0,
        pending: 2.0,
        available: 7.0,
      );

      expect(balance.available, 7.0);
      expect(balance.totalAvailable - balance.used - balance.pending, 7.0);
    });

    test('should create from JSON', () {
      final json = {
        'id': 'bal-001',
        'leave_type_name': 'Sick',
        'total_available': 8.0,
        'used': 1.0,
        'pending': 0.0,
        'available': 7.0,
      };

      final balance = LeaveBalance.fromJson(json);

      expect(balance.leaveTypeName, 'Sick');
      expect(balance.totalAvailable, 8.0);
      expect(balance.available, 7.0);
    });
  });
}
