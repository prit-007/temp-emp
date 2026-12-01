import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class LeaveType {
  final String id;
  final String name;
  final double annualLimit;
  final String? description;
  final String? createdAt;

  LeaveType({
    required this.id,
    required this.name,
    required this.annualLimit,
    this.description,
    this.createdAt,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      id: json['id'] as String,
      name: json['name'] as String,
      annualLimit: (json['annual_limit'] as num).toDouble(),
      description: json['description'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class LeaveTypeManagementScreen extends ConsumerStatefulWidget {
  const LeaveTypeManagementScreen({super.key});

  @override
  ConsumerState<LeaveTypeManagementScreen> createState() =>
      _LeaveTypeManagementScreenState();
}

class _LeaveTypeManagementScreenState
    extends ConsumerState<LeaveTypeManagementScreen> {
  List<LeaveType> _leaveTypes = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLeaveTypes();
  }

  Future<void> _loadLeaveTypes() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.get(ApiEndpoints.leaveTypes);
      final data = response.data['data'] as List<dynamic>;
      setState(() {
        _leaveTypes = data
            .map((e) => LeaveType.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load leave types: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteLeaveType(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Leave Type'),
        content: Text(
            'Are you sure you want to delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.delete('${ApiEndpoints.leaveTypes}/$id');
      _loadLeaveTypes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Leave type deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Type Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateDialog,
            tooltip: 'Add Leave Type',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _leaveTypes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_busy,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('No leave types configured'),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _showCreateDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Leave Type'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _leaveTypes.length,
                  itemBuilder: (context, index) {
                    final type = _leaveTypes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.event, color: Colors.blue.shade700),
                        ),
                        title: Text(type.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${type.annualLimit.toStringAsFixed(1)} days/year${type.description != null ? ' • ${type.description}' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () => _showEditDialog(type),
                              tooltip: 'Edit',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  size: 20, color: Colors.red),
                              onPressed: () =>
                                  _deleteLeaveType(type.id, type.name),
                              tooltip: 'Delete',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) => _LeaveTypeFormDialog(
        apiClient: ref.read(apiClientProvider),
        onSuccess: _loadLeaveTypes,
      ),
    );
  }

  void _showEditDialog(LeaveType type) {
    showDialog(
      context: context,
      builder: (context) => _LeaveTypeFormDialog(
        apiClient: ref.read(apiClientProvider),
        onSuccess: _loadLeaveTypes,
        existingType: type,
      ),
    );
  }
}

class _LeaveTypeFormDialog extends StatefulWidget {
  final ApiClient apiClient;
  final VoidCallback onSuccess;
  final LeaveType? existingType;

  const _LeaveTypeFormDialog({
    required this.apiClient,
    required this.onSuccess,
    this.existingType,
  });

  @override
  State<_LeaveTypeFormDialog> createState() => _LeaveTypeFormDialogState();
}

class _LeaveTypeFormDialogState extends State<_LeaveTypeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _limitController;
  late TextEditingController _descController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingType?.name ?? '');
    _limitController = TextEditingController(
      text: widget.existingType?.annualLimit.toString() ?? '',
    );
    _descController =
        TextEditingController(text: widget.existingType?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'annual_limit': double.parse(_limitController.text),
        'description': _descController.text.trim(),
      };

      if (widget.existingType != null) {
        await widget.apiClient.patch(
          '${ApiEndpoints.leaveTypes}/${widget.existingType!.id}',
          data: data,
        );
      } else {
        await widget.apiClient.post(ApiEndpoints.leaveTypes, data: data);
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onSuccess();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingType != null
                  ? 'Leave type updated successfully'
                  : 'Leave type created successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingType != null
          ? 'Edit Leave Type'
          : 'Create Leave Type'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _limitController,
                decoration: const InputDecoration(
                    labelText: 'Annual Limit (days)',
                    border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'Annual limit is required';
                  if (double.tryParse(v) == null)
                    return 'Must be a valid number';
                  if (double.parse(v) <= 0) return 'Must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    border: OutlineInputBorder()),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(widget.existingType != null ? 'Update' : 'Create'),
        ),
      ],
    );
  }
}
