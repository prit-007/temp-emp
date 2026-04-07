import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/branches/data/models/branch.dart';

final branchServiceProvider = Provider<BranchService>((ref) {
  return BranchService(ref.watch(apiClientProvider));
});

final branchesProvider = FutureProvider<List<Branch>>((ref) async {
  final service = ref.watch(branchServiceProvider);
  return service.getBranches();
});

class BranchService {
  final ApiClient api;

  BranchService(this.api);

  Future<List<Branch>> getBranches() async {
    final response = await api.get(ApiEndpoints.branches);
    final data = response.data as List? ?? [];
    return data
        .map((e) => Branch.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Branch> createBranch({
    required String name,
    String? code,
    String? address,
    String? city,
    String? state,
    String? country,
    String? phone,
    String? email,
    double latitude = 0,
    double longitude = 0,
    double radiusMeters = 100,
    bool isHeadquarters = false,
  }) async {
    final response = await api.post(ApiEndpoints.branches, data: {
      'name': name,
      'code': code,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'phone': phone,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'radius_meters': radiusMeters,
      'is_headquarters': isHeadquarters,
    });
    return Branch.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<Branch> updateBranch(String id, Map<String, dynamic> updates) async {
    final response =
        await api.patch('${ApiEndpoints.branches}/$id', data: updates);
    return Branch.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteBranch(String id) async {
    await api.delete('${ApiEndpoints.branches}/$id');
  }
}
