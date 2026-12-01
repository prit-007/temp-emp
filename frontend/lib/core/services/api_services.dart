import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class AuthService {
  final ApiClient api;
  final FlutterSecureStorage storage;

  AuthService(this.api, this.storage);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await api.post(ApiEndpoints.login, data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await api.post(ApiEndpoints.register, data: {
      'name': name,
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> selectCompany(String companyId) async {
    final response = await api.post(ApiEndpoints.selectCompany, data: {
      'company_id': companyId,
    });
    return response.data;
  }

  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'user_data');
    await storage.delete(key: 'company_id');
  }

  Future<bool> isAuthenticated() async {
    final token = await storage.read(key: 'auth_token');
    return token != null;
  }
}

class CompanyService {
  final ApiClient api;

  CompanyService(this.api);

  Future<List<Map<String, dynamic>>> getMyCompanies() async {
    final response = await api.get(ApiEndpoints.myCompanies);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createCompany({
    required String name,
    required String slug,
    String? description,
  }) async {
    final response = await api.post(ApiEndpoints.companies, data: {
      'name': name,
      'slug': slug,
      if (description != null) 'description': description,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getCompany(String companyId) async {
    final response = await api.get('${ApiEndpoints.companies}/$companyId');
    return response.data;
  }

  Future<List<Map<String, dynamic>>> getCompanyMembers(String companyId) async {
    final response =
        await api.get('${ApiEndpoints.companies}/$companyId/members');
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<void> addCompanyMember(
      String companyId, String employeeId, String role) async {
    await api.post('${ApiEndpoints.companies}/$companyId/members', data: {
      'employee_id': employeeId,
      'role': role,
    });
  }

  Future<void> removeCompanyMember(String companyId, String employeeId) async {
    await api
        .delete('${ApiEndpoints.companies}/$companyId/members/$employeeId');
  }
}

class AttendanceService {
  final ApiClient api;

  AttendanceService(this.api);

  Future<Map<String, dynamic>> punchIn({
    required double latitude,
    required double longitude,
    double? accuracy,
    String? deviceInfo,
  }) async {
    final response = await api.post(ApiEndpoints.punchIn, data: {
      'latitude': latitude,
      'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (deviceInfo != null) 'device_info': deviceInfo,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> punchOut({
    required double latitude,
    required double longitude,
    double? accuracy,
    String? deviceInfo,
  }) async {
    final response = await api.post(ApiEndpoints.punchOut, data: {
      'latitude': latitude,
      'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (deviceInfo != null) 'device_info': deviceInfo,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getSummary({String? date}) async {
    final response =
        await api.get(ApiEndpoints.attendanceSummary, queryParameters: {
      if (date != null) 'date': date,
    });
    return response.data;
  }
}

class LeaveService {
  final ApiClient api;

  LeaveService(this.api);

  Future<List<Map<String, dynamic>>> getLeaveTypes() async {
    final response = await api.get(ApiEndpoints.leaveTypes);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createLeaveType({
    required String name,
    required double annualLimit,
    String? description,
  }) async {
    final response = await api.post(ApiEndpoints.leaveTypes, data: {
      'name': name,
      'annual_limit': annualLimit,
      if (description != null) 'description': description,
    });
    return response.data;
  }

  Future<void> updateLeaveType(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.leaveTypes}/$id', data: updates);
  }

  Future<void> deleteLeaveType(String id) async {
    await api.delete('${ApiEndpoints.leaveTypes}/$id');
  }

  Future<Map<String, dynamic>> createLeaveRequest({
    required String leaveTypeId,
    required String startDate,
    required String endDate,
    String? reason,
    String? attachmentUrl,
    bool? halfDay,
  }) async {
    final response = await api.post(ApiEndpoints.leaveRequest, data: {
      'leave_type_id': leaveTypeId,
      'start_date': startDate,
      'end_date': endDate,
      if (reason != null) 'reason': reason,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      if (halfDay != null) 'half_day': halfDay,
    });
    return response.data;
  }

  Future<List<Map<String, dynamic>>> getMyLeaveRequests() async {
    final response = await api.get(ApiEndpoints.myLeaveRequests);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getLeaveBalances({int? year}) async {
    final response =
        await api.get(ApiEndpoints.leaveBalances, queryParameters: {
      if (year != null) 'year': year,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<void> cancelLeaveRequest(String requestId) async {
    await api.post(ApiEndpoints.cancelLeave, data: {'request_id': requestId});
  }

  Future<List<Map<String, dynamic>>> getPendingLeaves() async {
    final response = await api.get(ApiEndpoints.pendingLeaves);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<void> approveLeave(String requestId) async {
    await api.post(ApiEndpoints.approveLeave, data: {'request_id': requestId});
  }

  Future<void> rejectLeave(String requestId, {String? reason}) async {
    await api.post(ApiEndpoints.rejectLeave, data: {
      'request_id': requestId,
      if (reason != null) 'reason': reason,
    });
  }
}

class TaskService {
  final ApiClient api;

  TaskService(this.api);

  Future<List<Map<String, dynamic>>> getTasks(
      {String? status, String? assigneeId}) async {
    final response = await api.get(ApiEndpoints.tasks, queryParameters: {
      if (status != null) 'status': status,
      if (assigneeId != null) 'assignee_id': assigneeId,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createTask({
    required String title,
    String? description,
    String? assigneeId,
    String? projectId,
    String? priority,
    String? deadline,
  }) async {
    final response = await api.post(ApiEndpoints.tasks, data: {
      'title': title,
      if (description != null) 'description': description,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (projectId != null) 'project_id': projectId,
      if (priority != null) 'priority': priority,
      if (deadline != null) 'deadline': deadline,
    });
    return response.data;
  }

  Future<List<Map<String, dynamic>>> getMyTasks() async {
    final response = await api.get(ApiEndpoints.myTasks);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getTeamTasks() async {
    final response = await api.get(ApiEndpoints.teamTasks);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> getTask(String id) async {
    final response = await api.get('${ApiEndpoints.tasks}/$id');
    return response.data;
  }

  Future<void> updateTaskStatus(String id, String status) async {
    await api
        .patch('${ApiEndpoints.tasks}/$id/status', data: {'status': status});
  }

  Future<void> updateTask(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.tasks}/$id', data: updates);
  }

  Future<void> deleteTask(String id) async {
    await api.delete('${ApiEndpoints.tasks}/$id');
  }

  Future<void> logTime(String id, double hours, {String? note}) async {
    await api.post('${ApiEndpoints.tasks}/$id/time', data: {
      'hours': hours,
      if (note != null) 'note': note,
    });
  }
}

class LocationService {
  final ApiClient api;

  LocationService(this.api);

  Future<Map<String, dynamic>> pingLocation({
    required double latitude,
    required double longitude,
    double? accuracy,
    double? batteryLevel,
    String? deviceId,
    String? os,
    String? appVersion,
  }) async {
    final response = await api.post(ApiEndpoints.locationPing, data: {
      'latitude': latitude,
      'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (batteryLevel != null) 'battery_level': batteryLevel,
      if (deviceId != null) 'device_id': deviceId,
      if (os != null) 'os': os,
      if (appVersion != null) 'app_version': appVersion,
    });
    return response.data;
  }

  Future<List<Map<String, dynamic>>> getMyLocation({int? limit}) async {
    final response = await api.get(ApiEndpoints.locationMy, queryParameters: {
      if (limit != null) 'limit': limit,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getActiveLocations() async {
    final response = await api.post(ApiEndpoints.activeLocations);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getLocationHistory(String employeeId,
      {int? limit}) async {
    final response = await api.get(
        '${ApiEndpoints.locationMy}/history/$employeeId',
        queryParameters: {
          if (limit != null) 'limit': limit,
        });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }
}

class PayrollService {
  final ApiClient api;

  PayrollService(this.api);

  Future<List<Map<String, dynamic>>> getLedger(
      {String? month, String? employeeId}) async {
    final response =
        await api.get(ApiEndpoints.payrollLedger, queryParameters: {
      if (month != null) 'month': month,
      if (employeeId != null) 'employee_id': employeeId,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createLedgerEntry({
    required String employeeId,
    required String payrollMonth,
    required String entryType,
    required String description,
    required double amount,
    String? referenceRuleId,
    String? referenceLeaveId,
  }) async {
    final response = await api.post(ApiEndpoints.payrollLedger, data: {
      'employee_id': employeeId,
      'payroll_month': payrollMonth,
      'entry_type': entryType,
      'description': description,
      'amount': amount,
      if (referenceRuleId != null) 'reference_rule_id': referenceRuleId,
      if (referenceLeaveId != null) 'reference_leave_id': referenceLeaveId,
    });
    return response.data;
  }

  Future<void> approveEntry(String id) async {
    await api.post('${ApiEndpoints.payrollLedger}/$id/approve');
  }

  Future<void> reverseEntry(String id, {String? reason}) async {
    await api.post('${ApiEndpoints.payrollLedger}/$id/reverse', data: {
      if (reason != null) 'reason': reason,
    });
  }
}

class CalendarService {
  final ApiClient api;

  CalendarService(this.api);

  Future<List<Map<String, dynamic>>> getEvents(
      {String? startDate, String? endDate}) async {
    final response =
        await api.get(ApiEndpoints.calendarEvents, queryParameters: {
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createEvent({
    required String title,
    required String startDate,
    String? endDate,
    String? description,
    String? eventType,
    bool isAllDay = true,
    String? color,
  }) async {
    final response = await api.post(ApiEndpoints.calendarEvents, data: {
      'title': title,
      'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (description != null) 'description': description,
      if (eventType != null) 'event_type': eventType,
      'is_all_day': isAllDay,
      if (color != null) 'color': color,
    });
    return response.data;
  }

  Future<void> updateEvent(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.calendarEvents}/$id', data: updates);
  }

  Future<void> deleteEvent(String id) async {
    await api.delete('${ApiEndpoints.calendarEvents}/$id');
  }

  Future<List<Map<String, dynamic>>> getReminders() async {
    final response = await api.get(ApiEndpoints.calendarReminders);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createReminder({
    required String title,
    required String scheduledAt,
    String? message,
    String? reminderType,
    String? referenceId,
  }) async {
    final response = await api.post(ApiEndpoints.calendarReminders, data: {
      'title': title,
      'scheduled_at': scheduledAt,
      if (message != null) 'message': message,
      if (reminderType != null) 'reminder_type': reminderType,
      if (referenceId != null) 'reference_id': referenceId,
    });
    return response.data;
  }

  Future<void> markReminderRead(String id) async {
    await api.patch('${ApiEndpoints.calendarReminders}/$id/read');
  }
}

class ProjectService {
  final ApiClient api;

  ProjectService(this.api);

  Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await api.get('/projects');
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createProject({
    required String name,
    String? description,
    String? startDate,
    String? endDate,
    double? budget,
  }) async {
    final response = await api.post('/projects', data: {
      'name': name,
      if (description != null) 'description': description,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (budget != null) 'budget': budget,
    });
    return response.data;
  }

  Future<void> updateProject(String id, Map<String, dynamic> updates) async {
    await api.patch('/projects/$id', data: updates);
  }

  Future<void> deleteProject(String id) async {
    await api.delete('/projects/$id');
  }

  Future<List<Map<String, dynamic>>> getProjectMembers(String projectId) async {
    final response = await api.get('/projects/$projectId/members');
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<void> addProjectMember(String projectId, String employeeId,
      {String? role}) async {
    await api.post('/projects/$projectId/members', data: {
      'employee_id': employeeId,
      if (role != null) 'role': role,
    });
  }

  Future<void> removeProjectMember(String projectId, String employeeId) async {
    await api.delete('/projects/$projectId/members/$employeeId');
  }
}

class SettingsService {
  final ApiClient api;

  SettingsService(this.api);

  Future<Map<String, dynamic>> getSettings() async {
    final response = await api.get(ApiEndpoints.settings);
    return response.data;
  }

  Future<void> updateSettings(Map<String, dynamic> updates) async {
    await api.patch(ApiEndpoints.settings, data: updates);
  }

  Future<Map<String, dynamic>> getIndustryDefaults(String industry) async {
    final response =
        await api.get('${ApiEndpoints.settings}/industry/$industry');
    return response.data;
  }
}

class ShiftService {
  final ApiClient api;

  ShiftService(this.api);

  Future<List<Map<String, dynamic>>> getShifts() async {
    final response = await api.get(ApiEndpoints.shifts);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createShift({
    required String name,
    required String code,
    required String startTime,
    required String endTime,
    int gracePeriodMinutes = 15,
    String? color,
    String? description,
  }) async {
    final response = await api.post(ApiEndpoints.shifts, data: {
      'name': name,
      'code': code,
      'start_time': startTime,
      'end_time': endTime,
      'grace_period_minutes': gracePeriodMinutes,
      if (color != null) 'color': color,
      if (description != null) 'description': description,
    });
    return response.data;
  }

  Future<void> updateShift(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.shifts}/$id', data: updates);
  }

  Future<void> deleteShift(String id) async {
    await api.delete('${ApiEndpoints.shifts}/$id');
  }
}

class OvertimeService {
  final ApiClient api;

  OvertimeService(this.api);

  Future<List<Map<String, dynamic>>> getOvertime(
      {String? startDate, String? endDate}) async {
    final response = await api.get(ApiEndpoints.overtime, queryParameters: {
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createOvertime({
    required String date,
    required double hours,
    String type = 'regular',
    String? notes,
  }) async {
    final response = await api.post(ApiEndpoints.overtime, data: {
      'date': date,
      'hours': hours,
      'type': type,
      if (notes != null) 'notes': notes,
    });
    return response.data;
  }

  Future<void> approveOvertime(String id) async {
    await api.post('${ApiEndpoints.overtime}/$id/approve');
  }

  Future<void> rejectOvertime(String id) async {
    await api.post('${ApiEndpoints.overtime}/$id/reject');
  }
}

class BranchService {
  final ApiClient api;

  BranchService(this.api);

  Future<List<Map<String, dynamic>>> getBranches() async {
    final response = await api.get(ApiEndpoints.branches);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createBranch({
    required String name,
    String? code,
    String? address,
    String? city,
    String? state,
    String? country,
    String? phone,
    String? email,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    bool? isHeadquarters,
  }) async {
    final response = await api.post(ApiEndpoints.branches, data: {
      'name': name,
      if (code != null) 'code': code,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radiusMeters != null) 'radius_meters': radiusMeters,
      if (isHeadquarters != null) 'is_headquarters': isHeadquarters,
    });
    return response.data;
  }

  Future<void> updateBranch(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.branches}/$id', data: updates);
  }

  Future<void> deleteBranch(String id) async {
    await api.delete('${ApiEndpoints.branches}/$id');
  }
}

class OrgService {
  final ApiClient api;

  OrgService(this.api);

  Future<List<Map<String, dynamic>>> getOrgTree() async {
    final response = await api.get(ApiEndpoints.orgTree);
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createOrgUnit({
    required String name,
    required String unitType,
    String? parentId,
    String? managerId,
    String? description,
  }) async {
    final response = await api.post('/org', data: {
      'name': name,
      'unit_type': unitType,
      if (parentId != null) 'parent_id': parentId,
      if (managerId != null) 'manager_id': managerId,
      if (description != null) 'description': description,
    });
    return response.data;
  }

  Future<void> updateOrgUnit(String id, Map<String, dynamic> updates) async {
    await api.patch('/org/$id', data: updates);
  }

  Future<void> deleteOrgUnit(String id) async {
    await api.delete('/org/$id');
  }
}

class ReportsService {
  final ApiClient api;

  ReportsService(this.api);

  Future<Map<String, dynamic>> getSummary() async {
    final response = await api.get(ApiEndpoints.reportSummary);
    return response.data;
  }

  Future<List<Map<String, dynamic>>> getAttendanceReport(
      {String? startDate, String? endDate}) async {
    final response =
        await api.get(ApiEndpoints.reportAttendance, queryParameters: {
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getLeaveReport({String? year}) async {
    final response = await api.get(ApiEndpoints.reportLeave, queryParameters: {
      if (year != null) 'year': year,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> getPayrollReport({String? month}) async {
    final response =
        await api.get(ApiEndpoints.reportPayroll, queryParameters: {
      if (month != null) 'month': month,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }
}

class EmployeeImportService {
  final ApiClient api;

  EmployeeImportService(this.api);

  Future<Map<String, dynamic>> getTemplate() async {
    final response = await api.get(ApiEndpoints.employeeImportTemplate);
    return response.data;
  }

  Future<List<Map<String, dynamic>>> previewImport(
      List<Map<String, dynamic>> employees) async {
    final response = await api.post(ApiEndpoints.employeeImportPreview, data: {
      'employees': employees,
    });
    return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> executeImport(
      List<Map<String, dynamic>> employees) async {
    final response = await api.post(ApiEndpoints.employeeImportExecute, data: {
      'employees': employees,
    });
    return response.data;
  }
}

class PasswordResetService {
  final ApiClient api;

  PasswordResetService(this.api);

  Future<void> requestReset(String email) async {
    await api.post(ApiEndpoints.passwordResetRequest, data: {'email': email});
  }

  Future<void> confirmReset(String token, String password) async {
    await api.post(ApiEndpoints.passwordResetConfirm, data: {
      'token': token,
      'password': password,
    });
  }
}

// Provider definitions
final authServiceProvider = Provider<AuthService>((ref) {
  final api = ref.watch(apiClientProvider);
  final storage = ref.watch(storageProvider); // from auth_provider
  return AuthService(api, storage);
});

final companyServiceProvider = Provider<CompanyService>((ref) {
  return CompanyService(ref.watch(apiClientProvider));
});

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService(ref.watch(apiClientProvider));
});

final leaveServiceProvider = Provider<LeaveService>((ref) {
  return LeaveService(ref.watch(apiClientProvider));
});

final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService(ref.watch(apiClientProvider));
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService(ref.watch(apiClientProvider));
});

final payrollServiceProvider = Provider<PayrollService>((ref) {
  return PayrollService(ref.watch(apiClientProvider));
});

final calendarServiceProvider = Provider<CalendarService>((ref) {
  return CalendarService(ref.watch(apiClientProvider));
});

final projectServiceProvider = Provider<ProjectService>((ref) {
  return ProjectService(ref.watch(apiClientProvider));
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService(ref.watch(apiClientProvider));
});

final shiftServiceProvider = Provider<ShiftService>((ref) {
  return ShiftService(ref.watch(apiClientProvider));
});

final overtimeServiceProvider = Provider<OvertimeService>((ref) {
  return OvertimeService(ref.watch(apiClientProvider));
});

final branchServiceProvider = Provider<BranchService>((ref) {
  return BranchService(ref.watch(apiClientProvider));
});

final orgServiceProvider = Provider<OrgService>((ref) {
  return OrgService(ref.watch(apiClientProvider));
});

final reportsServiceProvider = Provider<ReportsService>((ref) {
  return ReportsService(ref.watch(apiClientProvider));
});

final employeeImportServiceProvider = Provider<EmployeeImportService>((ref) {
  return EmployeeImportService(ref.watch(apiClientProvider));
});

final passwordResetServiceProvider = Provider<PasswordResetService>((ref) {
  return PasswordResetService(ref.watch(apiClientProvider));
});
