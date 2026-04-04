import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_request.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_balance.dart';

class LeaveRepository {
  final ApiClient api;

  LeaveRepository(this.api);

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

  Future<LeaveRequest> createLeaveRequest({
    required String leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
    String? attachmentUrl,
  }) async {
    final response = await api.post(ApiEndpoints.leaveRequest, data: {
      'leave_type_id': leaveTypeId,
      'start_date': startDate,
      'end_date': endDate,
      'reason': reason,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
    });

    return LeaveRequest.fromJson(Map<String, dynamic>.from(response.data));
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
