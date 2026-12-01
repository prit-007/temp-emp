import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/employee_import/data/models/employee_import_models.dart';
import 'package:emp_manage_system/features/employee_import/presentation/providers/employee_import_provider.dart';

class EmployeeImportScreen extends ConsumerStatefulWidget {
  const EmployeeImportScreen({super.key});

  @override
  ConsumerState<EmployeeImportScreen> createState() =>
      _EmployeeImportScreenState();
}

class _EmployeeImportScreenState extends ConsumerState<EmployeeImportScreen> {
  File? _selectedFile;
  bool _isPreviewLoading = false;
  bool _isImporting = false;
  List<EmployeeImportRecord> _previewRecords = [];
  BulkImportResult? _importResult;
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Import Employees'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(
                    _currentStep == 0
                        ? 'Next'
                        : _currentStep == 1
                            ? 'Import'
                            : 'Done',
                  ),
                ),
                if (_currentStep > 0)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Select File'),
            content: _buildFileSelectionStep(),
            isActive: _currentStep >= 0,
            state:
                _selectedFile != null ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: const Text('Preview & Validate'),
            content: _buildPreviewStep(),
            isActive: _currentStep >= 1,
            state: _previewRecords.isNotEmpty
                ? StepState.complete
                : StepState.disabled,
          ),
          Step(
            title: const Text('Import Results'),
            content: _buildResultsStep(),
            isActive: _currentStep >= 2,
            state:
                _importResult != null ? StepState.complete : StepState.disabled,
          ),
        ],
      ),
    );
  }

  Widget _buildFileSelectionStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload a CSV or Excel file containing employee data.',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _pickFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 48,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  _selectedFile != null
                      ? 'Selected: ${_selectedFile!.path.split('/').last}'
                      : 'Tap to select file',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Supported formats: .csv, .xlsx, .xls',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (_selectedFile != null) ...[
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isPreviewLoading ? null : _previewFile,
            icon: _isPreviewLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.visibility),
            label: const Text('Preview Data'),
          ),
        ],
      ],
    );
  }

  Widget _buildPreviewStep() {
    if (_previewRecords.isEmpty) {
      return const Center(child: Text('No data to preview'));
    }

    final validCount =
        _previewRecords.where((r) => r.status == 'pending').length;
    final invalidCount =
        _previewRecords.where((r) => r.status == 'failed').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildStatusChip('Valid', validCount, Colors.green),
            const SizedBox(width: 8),
            _buildStatusChip('Invalid', invalidCount, Colors.red),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('#')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Role')),
                DataColumn(label: Text('Department')),
                DataColumn(label: Text('Status')),
              ],
              rows: _previewRecords.map((record) {
                return DataRow(cells: [
                  DataCell(Text('${record.rowNumber}')),
                  DataCell(Text(record.name)),
                  DataCell(Text(record.email)),
                  DataCell(Text(record.role)),
                  DataCell(Text(record.department)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: record.status == 'failed'
                            ? Colors.red.shade100
                            : Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        record.status == 'failed' ? 'Invalid' : 'Valid',
                        style: TextStyle(
                          color: record.status == 'failed'
                              ? Colors.red.shade900
                              : Colors.green.shade900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        ),
        if (invalidCount > 0) ...[
          const SizedBox(height: 16),
          const Text(
            'Invalid rows will be skipped during import.',
            style: TextStyle(color: Colors.orange, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildResultsStep() {
    if (_importResult == null) {
      return const Center(child: Text('No import results yet'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildResultCard(
                'Total', _importResult!.totalRows.toString(), Colors.blue),
            _buildResultCard('Success', _importResult!.successCount.toString(),
                Colors.green),
            _buildResultCard(
                'Failed', _importResult!.failureCount.toString(), Colors.red),
          ],
        ),
        const SizedBox(height: 16),
        if (_importResult!.failureCount > 0) ...[
          const Text(
            'Failed Records:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _importResult!.records
                  .where((r) => r.status == 'failed')
                  .length,
              itemBuilder: (context, index) {
                final failedRecords = _importResult!.records
                    .where((r) => r.status == 'failed')
                    .toList();
                final record = failedRecords[index];
                return ListTile(
                  leading: const Icon(Icons.error_outline, color: Colors.red),
                  title: Text('${record.name} (${record.email})'),
                  subtitle: Text(record.errorMessage),
                  dense: true,
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 4),
          Text('$label: $count',
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildResultCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'xls'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _previewRecords = [];
        _importResult = null;
        _currentStep = 0;
      });
    }
  }

  Future<void> _previewFile() async {
    if (_selectedFile == null) return;

    setState(() => _isPreviewLoading = true);

    try {
      final service = EmployeeImportService(ref.read(apiClientProvider));
      final previewData = await service.previewImport(_selectedFile!);

      setState(() {
        _previewRecords = (previewData['records'] as List<dynamic>)
            .map(
                (r) => EmployeeImportRecord.fromJson(r as Map<String, dynamic>))
            .toList();
        _currentStep = 1;
      });
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error previewing file: $e');
    } finally {
      setState(() => _isPreviewLoading = false);
    }
  }

  Future<void> _executeImport() async {
    if (_selectedFile == null) return;

    setState(() => _isImporting = true);

    try {
      final service = EmployeeImportService(ref.read(apiClientProvider));
      final result = await service.executeImport(_selectedFile!);

      setState(() {
        _importResult = result;
        _currentStep = 2;
      });

      if (result.failureCount == 0) {
        Fluttertoast.showToast(
            msg: 'Successfully imported ${result.successCount} employees');
      } else {
        Fluttertoast.showToast(
          msg:
              'Imported ${result.successCount} employees, ${result.failureCount} failed',
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error importing file: $e');
    } finally {
      setState(() => _isImporting = false);
    }
  }

  void _onStepContinue() {
    if (_currentStep == 0 &&
        _selectedFile != null &&
        _previewRecords.isNotEmpty) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      _executeImport();
    } else if (_currentStep == 2) {
      setState(() {
        _currentStep = 0;
        _selectedFile = null;
        _previewRecords = [];
        _importResult = null;
      });
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Template'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Required columns:'),
              Text('• name - Employee full name'),
              Text('• email - Employee email address'),
              Text(''),
              Text('Optional columns:'),
              Text('• phone - Contact number'),
              Text('• department - Department name'),
              Text('• role - owner, admin, manager, employee'),
              Text('• joining_date - YYYY-MM-DD format'),
              Text('• manager_email - Manager email'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
