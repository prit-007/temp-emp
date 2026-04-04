import 'package:flutter_test/flutter_test.dart';
import 'package:emp_manage_system/features/attendance/data/models/attendance_summary.dart';

void main() {
  group('AttendanceSummary Model', () {
    test('should calculate total hours from punch times', () {
      final summary = AttendanceSummary(
        employeeId: 'emp-001',
        date: DateTime(2026, 4, 2),
        punchInTime: DateTime(2026, 4, 2, 9, 0),
        punchOutTime: DateTime(2026, 4, 2, 18, 0),
        breakMinutes: 60,
        status: 'present',
      );

      expect(summary.totalHours, 8.0);
    });

    test('should return zero hours when not punched out', () {
      final summary = AttendanceSummary(
        employeeId: 'emp-001',
        date: DateTime(2026, 4, 2),
        punchInTime: DateTime(2026, 4, 2, 9, 0),
        punchOutTime: null,
        breakMinutes: 0,
        status: 'present',
      );

      expect(summary.totalHours, 0.0);
    });

    test('should create from JSON', () {
      final json = {
        'employee_id': 'emp-001',
        'date': '2026-04-02T00:00:00Z',
        'punch_in_time': '2026-04-02T09:00:00Z',
        'punch_out_time': '2026-04-02T18:00:00Z',
        'total_hours': 8.0,
        'break_minutes': 60,
        'status': 'present',
      };

      final summary = AttendanceSummary.fromJson(json);

      expect(summary.employeeId, 'emp-001');
      expect(summary.status, 'present');
      expect(summary.breakMinutes, 60);
    });
  });
}
