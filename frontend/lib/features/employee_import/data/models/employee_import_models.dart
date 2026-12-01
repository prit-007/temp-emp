class EmployeeImportRecord {
  final int rowNumber;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String role;
  final String joiningDate;
  final String managerEmail;
  final String status;
  final String errorMessage;
  final String employeeId;

  EmployeeImportRecord({
    required this.rowNumber,
    required this.name,
    required this.email,
    this.phone = '',
    this.department = '',
    this.role = 'employee',
    this.joiningDate = '',
    this.managerEmail = '',
    this.status = 'pending',
    this.errorMessage = '',
    this.employeeId = '',
  });

  factory EmployeeImportRecord.fromJson(Map<String, dynamic> json) {
    return EmployeeImportRecord(
      rowNumber: json['row_number'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      department: json['department'] ?? '',
      role: json['role'] ?? 'employee',
      joiningDate: json['joining_date'] ?? '',
      managerEmail: json['manager_email'] ?? '',
      status: json['status'] ?? 'pending',
      errorMessage: json['error_message'] ?? '',
      employeeId: json['employee_id'] ?? '',
    );
  }
}

class BulkImportResult {
  final int totalRows;
  final int successCount;
  final int failureCount;
  final List<EmployeeImportRecord> records;
  final String importedAt;
  final String importedBy;
  final String companyId;

  BulkImportResult({
    required this.totalRows,
    required this.successCount,
    required this.failureCount,
    required this.records,
    required this.importedAt,
    required this.importedBy,
    required this.companyId,
  });

  factory BulkImportResult.fromJson(Map<String, dynamic> json) {
    return BulkImportResult(
      totalRows: json['total_rows'] ?? 0,
      successCount: json['success_count'] ?? 0,
      failureCount: json['failure_count'] ?? 0,
      records: (json['records'] as List<dynamic>?)
              ?.map((r) =>
                  EmployeeImportRecord.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
      importedAt: json['imported_at'] ?? '',
      importedBy: json['imported_by'] ?? '',
      companyId: json['company_id'] ?? '',
    );
  }
}

class ImportTemplate {
  final List<String> columns;
  final List<Map<String, String>> sample;

  ImportTemplate({
    required this.columns,
    required this.sample,
  });

  factory ImportTemplate.fromJson(Map<String, dynamic> json) {
    return ImportTemplate(
      columns: (json['columns'] as List<dynamic>?)
              ?.map((c) => c.toString())
              .toList() ??
          [],
      sample: (json['sample'] as List<dynamic>?)
              ?.map((s) => Map<String, String>.from(s as Map))
              .toList() ??
          [],
    );
  }
}
