import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/company/data/models/company.dart';

final companyServiceProvider = Provider<CompanyService>((ref) {
  return CompanyService(ref.watch(apiClientProvider));
});

final myCompaniesProvider = FutureProvider<List<Company>>((ref) async {
  final service = ref.watch(companyServiceProvider);
  return service.getMyCompanies();
});

final selectedCompanyProvider =
    StateNotifierProvider<CompanyNotifier, Company?>((ref) {
  return CompanyNotifier(ref.watch(storageProvider));
});

class CompanyService {
  final ApiClient _apiClient;

  CompanyService(this._apiClient);

  Future<List<Company>> getMyCompanies() async {
    final response = await _apiClient.get(ApiEndpoints.myCompanies);
    final data = response.data['data'] as List<dynamic>;
    return data
        .map((c) => Company.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  Future<Company> createCompany({
    required String name,
    required String slug,
    String? description,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.companies,
      data: {
        'name': name,
        'slug': slug,
        if (description != null) 'description': description,
      },
    );
    return Company.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> selectCompany(String companyId) async {
    final response = await _apiClient.post(
      ApiEndpoints.selectCompany,
      data: {'company_id': companyId},
    );
    return response.data['data'] as Map<String, dynamic>;
  }
}

class CompanyNotifier extends StateNotifier<Company?> {
  final FlutterSecureStorage _storage;

  CompanyNotifier(this._storage) : super(null) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final companyJson = await _storage.read(key: 'selected_company');
      if (companyJson != null) {
        state =
            Company.fromJson(jsonDecode(companyJson) as Map<String, dynamic>);
      }
    } catch (_) {
      state = null;
    }
  }

  Future<void> selectCompany(Company company) async {
    await _storage.write(
        key: 'selected_company', value: jsonEncode(company.toJson()));
    state = company;
  }

  Future<void> clearCompany() async {
    await _storage.delete(key: 'selected_company');
    state = null;
  }
}
