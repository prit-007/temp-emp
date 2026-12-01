import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/shifts/data/models/shift.dart';

final shiftServiceProvider = Provider<ShiftService>((ref) {
  return ShiftService(ref.watch(apiClientProvider));
});

final shiftsProvider = FutureProvider<List<Shift>>((ref) async {
  final service = ref.watch(shiftServiceProvider);
  return service.getShifts();
});

class ShiftService {
  final ApiClient api;

  ShiftService(this.api);

  Future<List<Shift>> getShifts() async {
    final response = await api.get(ApiEndpoints.shifts);
    final data = response.data as List? ?? [];
    return data
        .map((e) => Shift.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Shift> createShift({
    required String name,
    required String code,
    required String startTime,
    required String endTime,
    int gracePeriodMinutes = 15,
    String color = '#3B82F6',
    String? description,
  }) async {
    final response = await api.post(ApiEndpoints.shifts, data: {
      'name': name,
      'code': code,
      'start_time': startTime,
      'end_time': endTime,
      'grace_period_minutes': gracePeriodMinutes,
      'color': color,
      if (description != null) 'description': description,
    });
    return Shift.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<Shift> updateShift(String id, Map<String, dynamic> updates) async {
    final response =
        await api.patch('${ApiEndpoints.shifts}/$id', data: updates);
    return Shift.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteShift(String id) async {
    await api.delete('${ApiEndpoints.shifts}/$id');
  }
}
