import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class OrgUnit {
  final String id;
  final String companyId;
  final String name;
  final String? parentId;
  final String unitType;
  final String? managerId;
  final String? description;
  final String? createdAt;

  OrgUnit({
    required this.id,
    required this.companyId,
    required this.name,
    this.parentId,
    required this.unitType,
    this.managerId,
    this.description,
    this.createdAt,
  });

  factory OrgUnit.fromJson(Map<String, dynamic> json) {
    return OrgUnit(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      name: json['name'] ?? '',
      parentId: json['parent_id'],
      unitType: json['unit_type'] ?? 'department',
      managerId: json['manager_id'],
      description: json['description'],
      createdAt: json['created_at'],
    );
  }
}

final orgTreeProvider = FutureProvider<List<OrgUnit>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.orgTree);
  final data = response.data as List? ?? [];
  return data
      .map((e) => OrgUnit.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

class OrgTreeService {
  final ApiClient api;

  OrgTreeService(this.api);

  Future<List<OrgUnit>> getOrgTree() async {
    final response = await api.get(ApiEndpoints.orgTree);
    final data = response.data as List? ?? [];
    return data
        .map((e) => OrgUnit.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<OrgUnit> createOrgUnit({
    required String name,
    required String unitType,
    String? parentId,
    String? managerId,
    String? description,
  }) async {
    final response = await api.post(ApiEndpoints.orgTree, data: {
      'name': name,
      'unit_type': unitType,
      if (parentId != null) 'parent_id': parentId,
      if (managerId != null) 'manager_id': managerId,
      if (description != null) 'description': description,
    });
    return OrgUnit.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> updateOrgUnit(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.orgTree}/$id', data: updates);
  }

  Future<void> deleteOrgUnit(String id) async {
    await api.delete('${ApiEndpoints.orgTree}/$id');
  }
}

final orgTreeServiceProvider = Provider<OrgTreeService>((ref) {
  return OrgTreeService(ref.watch(apiClientProvider));
});
