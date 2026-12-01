import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class OvertimeRecord {
  final String id;
  final String employeeId;
  final String companyId;
  final String date;
  final double hours;
  final String type;
  final double rateMultiplier;
  final String? approvedBy;
  final String status;
  final String? notes;
  final String? createdAt;

  OvertimeRecord({
    required this.id,
    required this.employeeId,
    required this.companyId,
    required this.date,
    required this.hours,
    this.type = 'regular',
    this.rateMultiplier = 1.5,
    this.approvedBy,
    this.status = 'pending',
    this.notes,
    this.createdAt,
  });

  factory OvertimeRecord.fromJson(Map<String, dynamic> json) {
    return OvertimeRecord(
      id: json['id'] ?? '',
      employeeId: json['employee_id'] ?? '',
      companyId: json['company_id'] ?? '',
      date: json['date'] ?? '',
      hours: (json['hours'] ?? 0).toDouble(),
      type: json['type'] ?? 'regular',
      rateMultiplier: (json['rate_multiplier'] ?? 1.5).toDouble(),
      approvedBy: json['approved_by'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'hours': hours,
      'type': type,
      if (notes != null) 'notes': notes,
    };
  }
}

final myOvertimeProvider = FutureProvider<List<OvertimeRecord>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.overtime);
  final data = response.data as List? ?? [];
  return data
      .map((e) => OvertimeRecord.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

final pendingOvertimeProvider =
    FutureProvider<List<OvertimeRecord>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get('${ApiEndpoints.overtime}/pending');
  final data = response.data as List? ?? [];
  return data
      .map((e) => OvertimeRecord.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

class OvertimeService {
  final ApiClient api;

  OvertimeService(this.api);

  Future<List<OvertimeRecord>> getMyOvertime(
      {String? startDate, String? endDate}) async {
    final response = await api.get(ApiEndpoints.overtime, queryParameters: {
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
    final data = response.data as List? ?? [];
    return data
        .map((e) => OvertimeRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<OvertimeRecord>> getPendingOvertime() async {
    final response = await api.get('${ApiEndpoints.overtime}/pending');
    final data = response.data as List? ?? [];
    return data
        .map((e) => OvertimeRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<OvertimeRecord> createOvertime({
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
    return OvertimeRecord.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> approveOvertime(String id) async {
    await api.post('${ApiEndpoints.overtime}/$id/approve');
  }

  Future<void> rejectOvertime(String id) async {
    await api.post('${ApiEndpoints.overtime}/$id/reject');
  }
}

final overtimeServiceProvider = Provider<OvertimeService>((ref) {
  return OvertimeService(ref.watch(apiClientProvider));
});
