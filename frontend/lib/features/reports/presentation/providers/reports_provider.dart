import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class ReportSummary {
  final int totalEmployees;
  final int activeEmployees;
  final int onLeave;
  final double attendanceRate;
  final double avgOvertimeHours;

  ReportSummary({
    required this.totalEmployees,
    required this.activeEmployees,
    required this.onLeave,
    required this.attendanceRate,
    required this.avgOvertimeHours,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    return ReportSummary(
      totalEmployees: json['total_employees'] ?? 0,
      activeEmployees: json['active_employees'] ?? 0,
      onLeave: json['on_leave'] ?? 0,
      attendanceRate: (json['attendance_rate'] ?? 0).toDouble(),
      avgOvertimeHours: (json['avg_overtime_hours'] ?? 0).toDouble(),
    );
  }
}

class AttendanceReport {
  final String employeeId;
  final String employeeName;
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final double attendanceRate;
  final List<Map<String, dynamic>> details;

  AttendanceReport({
    required this.employeeId,
    required this.employeeName,
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.attendanceRate,
    required this.details,
  });

  factory AttendanceReport.fromJson(Map<String, dynamic> json) {
    return AttendanceReport(
      employeeId: json['employee_id'] ?? '',
      employeeName: json['employee_name'] ?? '',
      totalDays: json['total_days'] ?? 0,
      presentDays: json['present_days'] ?? 0,
      absentDays: json['absent_days'] ?? 0,
      attendanceRate: (json['attendance_rate'] ?? 0).toDouble(),
      details: List<Map<String, dynamic>>.from(json['details'] ?? []),
    );
  }
}

class LeaveReport {
  final String employeeId;
  final String employeeName;
  final Map<String, double> leaveBalances;
  final List<Map<String, dynamic>> leaveRequests;

  LeaveReport({
    required this.employeeId,
    required this.employeeName,
    required this.leaveBalances,
    required this.leaveRequests,
  });

  factory LeaveReport.fromJson(Map<String, dynamic> json) {
    return LeaveReport(
      employeeId: json['employee_id'] ?? '',
      employeeName: json['employee_name'] ?? '',
      leaveBalances: Map<String, double>.from(json['leave_balances'] ?? {}),
      leaveRequests:
          List<Map<String, dynamic>>.from(json['leave_requests'] ?? []),
    );
  }
}

class PayrollReport {
  final String employeeId;
  final String employeeName;
  final double basicSalary;
  final double allowances;
  final double deductions;
  final double netSalary;
  final String payrollMonth;

  PayrollReport({
    required this.employeeId,
    required this.employeeName,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.netSalary,
    required this.payrollMonth,
  });

  factory PayrollReport.fromJson(Map<String, dynamic> json) {
    return PayrollReport(
      employeeId: json['employee_id'] ?? '',
      employeeName: json['employee_name'] ?? '',
      basicSalary: (json['basic_salary'] ?? 0).toDouble(),
      allowances: (json['allowances'] ?? 0).toDouble(),
      deductions: (json['deductions'] ?? 0).toDouble(),
      netSalary: (json['net_salary'] ?? 0).toDouble(),
      payrollMonth: json['payroll_month'] ?? '',
    );
  }
}

final reportSummaryProvider = FutureProvider<ReportSummary>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.reportSummary);
  return ReportSummary.fromJson(Map<String, dynamic>.from(response.data));
});

final attendanceReportProvider =
    FutureProvider<List<AttendanceReport>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.reportAttendance);
  final data = response.data as List? ?? [];
  return data
      .map((e) => AttendanceReport.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

final leaveReportProvider = FutureProvider<List<LeaveReport>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.reportLeave);
  final data = response.data as List? ?? [];
  return data
      .map((e) => LeaveReport.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

final payrollReportProvider = FutureProvider<List<PayrollReport>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.reportPayroll);
  final data = response.data as List? ?? [];
  return data
      .map((e) => PayrollReport.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

class ReportsService {
  final ApiClient api;

  ReportsService(this.api);

  Future<ReportSummary> getSummary() async {
    final response = await api.get(ApiEndpoints.reportSummary);
    return ReportSummary.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<List<AttendanceReport>> getAttendanceReport(
      {String? startDate, String? endDate}) async {
    final response =
        await api.get(ApiEndpoints.reportAttendance, queryParameters: {
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
    final data = response.data as List? ?? [];
    return data
        .map((e) => AttendanceReport.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<LeaveReport>> getLeaveReport({String? year}) async {
    final response = await api.get(ApiEndpoints.reportLeave, queryParameters: {
      if (year != null) 'year': year,
    });
    final data = response.data as List? ?? [];
    return data
        .map((e) => LeaveReport.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<PayrollReport>> getPayrollReport({String? month}) async {
    final response =
        await api.get(ApiEndpoints.reportPayroll, queryParameters: {
      if (month != null) 'month': month,
    });
    final data = response.data as List? ?? [];
    return data
        .map((e) => PayrollReport.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

final reportsServiceProvider = Provider<ReportsService>((ref) {
  return ReportsService(ref.watch(apiClientProvider));
});
