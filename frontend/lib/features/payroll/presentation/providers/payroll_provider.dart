import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/payroll/data/models/payroll_ledger_entry.dart';

final payrollServiceProvider = Provider<PayrollService>((ref) {
  return PayrollService(ref.watch(apiClientProvider));
});

final payrollLedgerProvider =
    FutureProvider.family<List<PayrollLedgerEntry>, String>((ref, month) async {
  final service = ref.watch(payrollServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  return service.getLedger(user.id, month);
});

final createLedgerEntryProvider =
    FutureProvider.family<void, PayrollLedgerEntry>((ref, entry) async {
  final service = ref.watch(payrollServiceProvider);
  await service.createEntry(entry);
});

final approveLedgerEntryProvider =
    FutureProvider.family<void, String>((ref, entryId) async {
  final service = ref.watch(payrollServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  await service.approveEntry(entryId, user.id);
});

final reverseLedgerEntryProvider = FutureProvider.family<void,
    ({String entryId, String reason})>((ref, params) async {
  final service = ref.watch(payrollServiceProvider);
  final user = ref.watch(authStateProvider).value;
  if (user == null) throw Exception('Not authenticated');

  await service.reverseEntry(params.entryId, params.reason, user.id);
});

class PayrollService {
  final ApiClient api;

  PayrollService(this.api);

  Future<List<PayrollLedgerEntry>> getLedger(String employeeId, String month) async {
    final response = await api.get(
      ApiEndpoints.payrollLedger,
      queryParameters: {
        'employee_id': employeeId,
        'month': month,
      },
    );

    final data = response.data as List;
    return data
        .map((e) => PayrollLedgerEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> createEntry(PayrollLedgerEntry entry) async {
    await api.post(ApiEndpoints.payrollLedger, data: entry.toJson());
  }

  Future<void> approveEntry(String entryId, String approverId) async {
    await api.post(ApiEndpoints.payrollLedger, data: {
      'entry_id': entryId,
      'approver_id': approverId,
    });
  }

  Future<void> reverseEntry(String entryId, String reason, String approverId) async {
    await api.post(ApiEndpoints.payrollLedger, data: {
      'entry_id': entryId,
      'reason': reason,
      'approver_id': approverId,
    });
  }
}
