import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class OvertimeScreen extends ConsumerStatefulWidget {
  const OvertimeScreen({super.key});

  @override
  ConsumerState<OvertimeScreen> createState() => _OvertimeScreenState();
}

class _OvertimeScreenState extends ConsumerState<OvertimeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _pendingOvertime = [];
  List<dynamic> _myOvertime = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final api = ref.read(apiClientProvider);
      final pendingResp = await api.get(ApiEndpoints.overtime);
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final myResp = await api.get(
        ApiEndpoints.overtime,
        queryParameters: {
          'start_date': DateFormat('yyyy-MM-dd').format(monthStart),
          'end_date': DateFormat('yyyy-MM-dd').format(now),
        },
      );

      setState(() {
        _pendingOvertime = (pendingResp.data['data'] as List<dynamic>?) ?? [];
        _myOvertime = (myResp.data['data'] as List<dynamic>?) ?? [];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load overtime: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Overtime Tracking'),
        actions: [
          IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showOvertimeDialog,
              tooltip: 'Request Overtime'),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAll),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Overtime', icon: Icon(Icons.person, size: 18)),
            Tab(
                text: 'Pending Approvals',
                icon: Icon(Icons.pending_actions, size: 18)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [_buildMyOvertimeTab(), _buildPendingTab()],
            ),
    );
  }

  Widget _buildMyOvertimeTab() {
    if (_myOvertime.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.access_time, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('No overtime recorded this month'),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _showOvertimeDialog,
              icon: const Icon(Icons.add),
              label: const Text('Request Overtime'),
            ),
          ],
        ),
      );
    }

    final totalHours = _myOvertime.fold<double>(
      0,
      (sum, item) => sum + ((item['hours'] ?? 0) as num).toDouble(),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat('Total Hours', '${totalHours.toStringAsFixed(1)}h',
                      Icons.access_time, Colors.blue),
                  _buildStat('Records', '${_myOvertime.length}', Icons.receipt,
                      Colors.teal),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _myOvertime.length,
            itemBuilder: (context, index) {
              final item = _myOvertime[index];
              final statusColors = {
                'pending': Colors.orange,
                'approved': Colors.green,
                'rejected': Colors.red,
              };
              final statusColor = statusColors[item['status']] ?? Colors.grey;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.access_time, color: statusColor),
                  ),
                  title: Text('${item['hours']} hours'),
                  subtitle: Text(
                    '${item['type'] ?? 'regular'} • ${item['date'] ?? 'N/A'}${item['notes'] != null ? ' • ${item['notes']}' : ''}',
                  ),
                  trailing: Chip(
                    label: Text(item['status'] ?? 'pending',
                        style: const TextStyle(fontSize: 12)),
                    backgroundColor: statusColor.withOpacity(0.1),
                    labelStyle: TextStyle(color: statusColor),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildPendingTab() {
    if (_pendingOvertime.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('No pending overtime approvals'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pendingOvertime.length,
      itemBuilder: (context, index) {
        final item = _pendingOvertime[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text('Employee ${item['employee_id']}'),
            subtitle: Text(
                '${item['hours']}h • ${item['type'] ?? 'regular'} • ${item['date'] ?? 'N/A'}${item['notes'] != null ? '\n${item['notes']}' : ''}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => _approveOvertime(item['id']),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => _rejectOvertime(item['id']),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _approveOvertime(String id) async {
    try {
      final api = ref.read(apiClientProvider);
      await api.post('${ApiEndpoints.overtime}/$id/approve');
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Overtime approved')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  Future<void> _rejectOvertime(String id) async {
    try {
      final api = ref.read(apiClientProvider);
      await api.post('${ApiEndpoints.overtime}/$id/reject');
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Overtime rejected')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  void _showOvertimeDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          _OvertimeRequestDialog(apiClient: ref.read(apiClientProvider)),
    ).then((v) {
      if (v == true) _loadAll();
    });
  }
}

class _OvertimeRequestDialog extends StatefulWidget {
  final ApiClient apiClient;
  const _OvertimeRequestDialog({required this.apiClient});

  @override
  State<_OvertimeRequestDialog> createState() => _OvertimeRequestDialogState();
}

class _OvertimeRequestDialogState extends State<_OvertimeRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  DateTime _date = DateTime.now();
  double _hours = 1.0;
  String _type = 'regular';
  final _notesCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.apiClient.post(ApiEndpoints.overtime, data: {
        'date': DateFormat('yyyy-MM-dd').format(_date),
        'hours': _hours,
        'type': _type,
        'rate_multiplier': _type == 'holiday' ? 2.0 : 1.5,
        'notes': _notesCtrl.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request Overtime'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                      labelText: 'Date', border: OutlineInputBorder()),
                  child: Text(DateFormat('yyyy-MM-dd').format(_date)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _hours.toString(),
                decoration: const InputDecoration(
                    labelText: 'Hours', border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Invalid number';
                  if (double.parse(v) <= 0) return 'Must be positive';
                  return null;
                },
                onChanged: (v) => _hours = double.tryParse(v) ?? 1.0,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                    labelText: 'Type', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(
                      value: 'regular', child: Text('Regular (1.5x)')),
                  DropdownMenuItem(
                      value: 'holiday', child: Text('Holiday (2.0x)')),
                  DropdownMenuItem(
                      value: 'weekend', child: Text('Weekend (1.5x)')),
                ],
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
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
            child: const Text('Submit')),
      ],
    );
  }
}
