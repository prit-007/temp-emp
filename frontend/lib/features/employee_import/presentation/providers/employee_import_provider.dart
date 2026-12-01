import 'dart:io';

import 'package:dio/dio.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/employee_import/data/models/employee_import_models.dart';

class EmployeeImportService {
  final ApiClient _apiClient;

  EmployeeImportService(this._apiClient);

  Future<ImportTemplate> getTemplate() async {
    final response = await _apiClient.get(ApiEndpoints.employeeImportTemplate);
    return ImportTemplate.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> previewImport(File file) async {
    final fileName = file.path.split('/').last.toLowerCase();
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      ),
    });

    final response = await _apiClient.post(
      ApiEndpoints.employeeImportPreview,
      data: formData,
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<BulkImportResult> executeImport(File file) async {
    final fileName = file.path.split('/').last.toLowerCase();
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      ),
    });

    final response = await _apiClient.post(
      ApiEndpoints.employeeImportExecute,
      data: formData,
    );
    return BulkImportResult.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }
}
