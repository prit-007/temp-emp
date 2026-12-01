import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class CompanySettingsScreen extends ConsumerStatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  ConsumerState<CompanySettingsScreen> createState() =>
      _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends ConsumerState<CompanySettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  Map<String, dynamic>? _settings;
  List<dynamic> _shifts = [];
  List<dynamic> _branches = [];
  List<dynamic> _orgUnits = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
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
      final settingsResp = await api.get(ApiEndpoints.settings);
      final shiftsResp = await api.get(ApiEndpoints.shifts);
      final branchesResp = await api.get(ApiEndpoints.branches);
      final orgResp = await api.get(ApiEndpoints.orgTree);

      setState(() {
        _settings = settingsResp.data['data'] as Map<String, dynamic>?;
        _shifts = (shiftsResp.data['data'] as List<dynamic>?) ?? [];
        _branches = (branchesResp.data['data'] as List<dynamic>?) ?? [];
        _orgUnits = (orgResp.data['data'] as List<dynamic>?) ?? [];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load settings: $e')),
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
        title: const Text('Company Settings'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAll),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'General', icon: Icon(Icons.settings, size: 18)),
            Tab(text: 'Shifts', icon: Icon(Icons.schedule, size: 18)),
            Tab(text: 'Branches', icon: Icon(Icons.business, size: 18)),
            Tab(text: 'Org Chart', icon: Icon(Icons.account_tree, size: 18)),
            Tab(text: 'Industry', icon: Icon(Icons.category, size: 18)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildGeneralTab(),
                _buildShiftsTab(),
                _buildBranchesTab(),
                _buildOrgChartTab(),
                _buildIndustryTab(),
              ],
            ),
    );
  }

  Widget _buildGeneralTab() {
    if (_settings == null) {
      return const Center(
          child: Text('No settings configured. Create a company first.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
              'Industry', _settings!['industry'] ?? 'Not set', Icons.category),
          _buildInfoCard('Company Size',
              _settings!['company_size'] ?? 'Not set', Icons.people),
          _buildInfoCard(
              'Timezone', _settings!['timezone'] ?? 'UTC', Icons.public),
          _buildInfoCard(
              'Currency', _settings!['currency'] ?? 'USD', Icons.attach_money),
          _buildInfoCard('Fiscal Year Start',
              _settings!['fiscal_year_start'] ?? 'Jan 1', Icons.calendar_today),
          _buildInfoCard('Week Starts',
              _settings!['week_start_day'] ?? 'Monday', Icons.date_range),
          _buildInfoCard('Language',
              _settings!['default_language'] ?? 'English', Icons.language),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }

  Widget _buildShiftsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Shifts',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showShiftDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Shift'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _shifts.isEmpty
              ? const Center(child: Text('No shifts configured'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _shifts.length,
                  itemBuilder: (context, index) {
                    final shift = _shifts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: (shift['color'] as String? ?? '#3B82F6')
                                    .contains('#')
                                ? Color(int.parse((shift['color'] as String)
                                        .replaceAll('#', '0xFF')))
                                    .withOpacity(0.2)
                                : Colors.blue.shade100,
                            shape: BoxShape.circle,
                          ),
                          child:
                              Icon(Icons.schedule, color: Colors.blue.shade700),
                        ),
                        title: Text(shift['name'] ?? ''),
                        subtitle: Text(
                            '${shift['start_time'] ?? ''} - ${shift['end_time'] ?? ''}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                '${shift['grace_period_minutes'] ?? 15}min grace'),
                            const SizedBox(width: 8),
                            Switch(
                              value: shift['is_active'] ?? true,
                              onChanged: (v) {},
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildBranchesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Branches',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showBranchDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Branch'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _branches.isEmpty
              ? const Center(child: Text('No branches configured'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _branches.length,
                  itemBuilder: (context, index) {
                    final branch = _branches[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          branch['is_headquarters'] == true
                              ? Icons.home
                              : Icons.business,
                          color: branch['is_headquarters'] == true
                              ? Colors.amber
                              : Colors.blue,
                        ),
                        title: Text(branch['name'] ?? ''),
                        subtitle: Text([
                          branch['city'],
                          branch['state'],
                          branch['country']
                        ].where((e) => e != null).join(', ')),
                        trailing: branch['is_headquarters'] == true
                            ? const Chip(
                                label:
                                    Text('HQ', style: TextStyle(fontSize: 12)))
                            : null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOrgChartTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Organization Structure',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showOrgUnitDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Unit'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _orgUnits.isEmpty
              ? const Center(child: Text('No organizational units'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _orgUnits.length,
                  itemBuilder: (context, index) {
                    final unit = _orgUnits[index];
                    final indent = unit['parent_id'] != null ? 24.0 : 0.0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        contentPadding:
                            EdgeInsets.only(left: 16 + indent, right: 16),
                        leading: Icon(
                          unit['unit_type'] == 'department'
                              ? Icons.work
                              : Icons.account_tree,
                          color: Colors.teal,
                        ),
                        title: Text(unit['name'] ?? ''),
                        subtitle: Text(unit['unit_type'] ?? 'department'),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildIndustryTab() {
    final industries = [
      'IT',
      'Manufacturing',
      'Healthcare',
      'Retail',
      'Construction',
      'Education',
      'Hospitality',
      'Logistics',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Your Industry',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'This will configure default shifts, departments, and attendance policies for your industry.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemCount: industries.length,
            itemBuilder: (context, index) {
              final industry = industries[index].toLowerCase();
              final isSelected = _settings?['industry'] == industry;
              return Card(
                color: isSelected
                    ? Theme.of(context).primaryColor.withOpacity(0.1)
                    : null,
                child: InkWell(
                  onTap: () => _selectIndustry(industry),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_getIndustryIcon(industry),
                            size: 32, color: Theme.of(context).primaryColor),
                        const SizedBox(height: 8),
                        Text(
                          industries[index],
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _getIndustryIcon(String industry) {
    switch (industry) {
      case 'it':
        return Icons.computer;
      case 'manufacturing':
        return Icons.factory;
      case 'healthcare':
        return Icons.medical_services;
      case 'retail':
        return Icons.shopping_cart;
      case 'construction':
        return Icons.construction;
      case 'education':
        return Icons.school;
      case 'hospitality':
        return Icons.hotel;
      case 'logistics':
        return Icons.local_shipping;
      default:
        return Icons.category;
    }
  }

  Future<void> _selectIndustry(String industry) async {
    try {
      final api = ref.read(apiClientProvider);
      await api.patch(
        ApiEndpoints.settings,
        data: {'industry': industry},
      );
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Industry set to ${industry[0].toUpperCase()}${industry.substring(1)}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update industry: $e')),
        );
      }
    }
  }

  void _showShiftDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          _ShiftDialog(apiClient: ref.read(apiClientProvider)),
    ).then((v) {
      if (v == true) _loadAll();
    });
  }

  void _showBranchDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          _BranchDialog(apiClient: ref.read(apiClientProvider)),
    ).then((v) {
      if (v == true) _loadAll();
    });
  }

  void _showOrgUnitDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          _OrgUnitDialog(apiClient: ref.read(apiClientProvider)),
    ).then((v) {
      if (v == true) _loadAll();
    });
  }
}

class _ShiftDialog extends StatefulWidget {
  final ApiClient apiClient;
  const _ShiftDialog({required this.apiClient});

  @override
  State<_ShiftDialog> createState() => _ShiftDialogState();
}

class _ShiftDialogState extends State<_ShiftDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  String _startTime = '09:00';
  String _endTime = '17:00';
  int _grace = 15;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.apiClient.post(ApiEndpoints.shifts, data: {
        'name': _nameCtrl.text,
        'code': _codeCtrl.text,
        'start_time': _startTime,
        'end_time': _endTime,
        'grace_period_minutes': _grace,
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
      title: const Text('Add Shift'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Name', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _codeCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Code', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _TimePicker('Start', _startTime,
                          (t) => setState(() => _startTime = t))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _TimePicker('End', _endTime,
                          (t) => setState(() => _endTime = t))),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _grace.toString(),
                decoration: const InputDecoration(
                    labelText: 'Grace Period (minutes)',
                    border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                onChanged: (v) => _grace = int.tryParse(v) ?? 15,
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
            child: const Text('Create')),
      ],
    );
  }
}

class _TimePicker extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  const _TimePicker(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final parts = value.split(':');
        final time = await showTimePicker(
          context: context,
          initialTime:
              TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
        );
        if (time != null) {
          onChanged(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}');
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        child: Text(value),
      ),
    );
  }
}

class _BranchDialog extends StatefulWidget {
  final ApiClient apiClient;
  const _BranchDialog({required this.apiClient});
  @override
  State<_BranchDialog> createState() => _BranchDialogState();
}

class _BranchDialogState extends State<_BranchDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  bool _isHQ = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.apiClient.post(ApiEndpoints.branches, data: {
        'name': _nameCtrl.text,
        'city': _cityCtrl.text,
        'state': _stateCtrl.text,
        'country': _countryCtrl.text,
        'is_headquarters': _isHQ,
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
      title: const Text('Add Branch'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Branch Name', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(
                      labelText: 'City', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _stateCtrl,
                  decoration: const InputDecoration(
                      labelText: 'State', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _countryCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Country', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              SwitchListTile(
                  title: const Text('Headquarters'),
                  value: _isHQ,
                  onChanged: (v) => setState(() => _isHQ = v)),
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
            child: const Text('Create')),
      ],
    );
  }
}

class _OrgUnitDialog extends StatefulWidget {
  final ApiClient apiClient;
  const _OrgUnitDialog({required this.apiClient});
  @override
  State<_OrgUnitDialog> createState() => _OrgUnitDialogState();
}

class _OrgUnitDialogState extends State<_OrgUnitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _type = 'department';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.apiClient.post(ApiEndpoints.orgTree,
          data: {'name': _nameCtrl.text, 'unit_type': _type});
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
      title: const Text('Add Organizational Unit'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                  labelText: 'Type', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(
                    value: 'department', child: Text('Department')),
                DropdownMenuItem(value: 'division', child: Text('Division')),
                DropdownMenuItem(value: 'team', child: Text('Team')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            child: const Text('Create')),
      ],
    );
  }
}
