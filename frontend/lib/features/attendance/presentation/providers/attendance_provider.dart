import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/attendance/data/models/attendance_summary.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService(ref.watch(apiClientProvider));
});

final todaySummaryProvider = FutureProvider<AttendanceSummary>((ref) async {
  final service = ref.watch(attendanceServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  final response = await service.getTodaySummary(user.id);
  return response;
});

final punchInProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(attendanceServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  await service.punchIn(user.id);
  ref.invalidate(todaySummaryProvider);
});

final punchOutProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(attendanceServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  await service.punchOut(user.id);
  ref.invalidate(todaySummaryProvider);
});

class AttendanceService {
  final ApiClient api;

  AttendanceService(this.api);

  Future<AttendanceSummary> getTodaySummary(String employeeId) async {
    final today = DateTime.now();
    final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final response = await api.get(
      ApiEndpoints.attendanceSummary,
      queryParameters: {
        'employee_id': employeeId,
        'date': dateStr,
      },
    );

    return AttendanceSummary.fromJson(response.data);
  }

  Future<void> punchIn(String employeeId) async {
    await api.post(ApiEndpoints.punchIn, data: {
      'employee_id': employeeId,
    });
  }

  Future<void> punchOut(String employeeId) async {
    await api.post(ApiEndpoints.punchOut, data: {
      'employee_id': employeeId,
    });
  }
}
