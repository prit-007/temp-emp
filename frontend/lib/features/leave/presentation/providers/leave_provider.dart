import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_request.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_balance.dart';

final leaveServiceProvider = Provider<LeaveService>((ref) {
  return LeaveService(ref.watch(apiClientProvider));
});

final myLeaveRequestsProvider = FutureProvider<List<LeaveRequest>>((ref) async {
  final service = ref.watch(leaveServiceProvider);
  return service.getMyLeaveRequests();
});

final leaveBalancesProvider = FutureProvider<List<LeaveBalance>>((ref) async {
  final service = ref.watch(leaveServiceProvider);
  return service.getLeaveBalances();
});

final leaveTypesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(leaveServiceProvider);
  return service.getLeaveTypes();
});

final createLeaveRequestProvider = FutureProvider.family<void, LeaveRequestRequest>((ref, request) async {
  final service = ref.watch(leaveServiceProvider);
  await service.createLeaveRequest(request);
  ref.invalidate(myLeaveRequestsProvider);
  ref.invalidate(leaveBalancesProvider);
});

class LeaveService {
  final ApiClient api;

  LeaveService(this.api);

  Future<List<Map<String, dynamic>>> getLeaveTypes() async {
    final response = await api.get(ApiEndpoints.leaveTypes);
    return List<Map<String, dynamic>>.from(response.data);
  }

  Future<List<LeaveRequest>> getMyLeaveRequests() async {
    final response = await api.get(ApiEndpoints.myLeaveRequests);
    final data = response.data as List;
    return data.map((e) => LeaveRequest.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<LeaveBalance>> getLeaveBalances() async {
    final response = await api.get(ApiEndpoints.leaveBalances);
    final data = response.data as List;
    return data.map((e) => LeaveBalance.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> createLeaveRequest(LeaveRequestRequest request) async {
    await api.post(ApiEndpoints.leaveRequest, data: request.toJson());
  }

  Future<void> cancelLeaveRequest(String requestId) async {
    await api.post(ApiEndpoints.cancelLeave, data: {'request_id': requestId});
  }

  Future<void> approveLeaveRequest(String requestId) async {
    await api.post(ApiEndpoints.approveLeave, data: {'request_id': requestId});
  }

  Future<void> rejectLeaveRequest(String requestId) async {
    await api.post(ApiEndpoints.rejectLeave, data: {'request_id': requestId});
  }
}

class LeaveRequestRequest {
  final String leaveTypeId;
  final String startDate;
  final String endDate;
  final String reason;
  final String? attachmentUrl;

  LeaveRequestRequest({
    required this.leaveTypeId,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.attachmentUrl,
  });

  Map<String, dynamic> toJson() => {
        'leave_type_id': leaveTypeId,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      };
}
