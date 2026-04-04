import 'package:dio/dio.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/attendance/data/models/attendance_summary.dart';

class AttendanceRepository {
  final ApiClient api;

  AttendanceRepository(this.api);

  Future<AttendanceSummary> getTodaySummary(String employeeId) async {
    final today = DateTime.now();
    final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final response = await api.get(
      ApiEndpoints.attendanceSummary,
      queryParameters: {'employee_id': employeeId, 'date': dateStr},
    );

    return AttendanceSummary.fromJson(response.data);
  }

  Future<void> punchIn(String employeeId) async {
    await api.post(ApiEndpoints.punchIn, data: {'employee_id': employeeId});
  }

  Future<void> punchOut(String employeeId) async {
    await api.post(ApiEndpoints.punchOut, data: {'employee_id': employeeId});
  }

  Future<List<AttendanceSummary>> getWeeklySummary(String employeeId) async {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    final summaries = <AttendanceSummary>[];

    for (var i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      try {
        final response = await api.get(
          ApiEndpoints.attendanceSummary,
          queryParameters: {'employee_id': employeeId, 'date': dateStr},
        );
        summaries.add(AttendanceSummary.fromJson(response.data));
      } catch (e) {
        summaries.add(AttendanceSummary(
          employeeId: employeeId,
          date: date,
          status: 'absent',
        ));
      }
    }

    return summaries;
  }
}
