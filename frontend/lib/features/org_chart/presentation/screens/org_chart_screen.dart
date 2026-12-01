import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class OrgChartScreen extends ConsumerStatefulWidget {
  const OrgChartScreen({super.key});

  @override
  ConsumerState<OrgChartScreen> createState() => _OrgChartScreenState();
}

class _OrgChartScreenState extends ConsumerState<OrgChartScreen> {
  List<dynamic> _units = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrgTree();
  }

  Future<void> _loadOrgTree() async {
    setState(() => _isLoading = true);
    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.get(ApiEndpoints.orgTree);
      setState(() {
        _units = (resp.data['data'] as List<dynamic>?) ?? [];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load org chart: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<dynamic> _getRootUnits() {
    return _units.where((u) => u['parent_id'] == null).toList();
  }

  List<dynamic> _getChildren(String parentId) {
    return _units.where((u) => u['parent_id'] == parentId).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organization Chart'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrgTree),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _units.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_tree,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('No organizational units defined'),
                      const SizedBox(height: 8),
                      const Text('Add departments, divisions, or teams',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: _getRootUnits()
                        .map((unit) => _buildOrgNode(unit, 0))
                        .toList(),
                  ),
                ),
    );
  }

  Widget _buildOrgNode(Map<String, dynamic> unit, int depth) {
    final children = _getChildren(unit['id'] as String);
    final typeIcons = {
      'division': Icons.apartment,
      'department': Icons.work,
      'team': Icons.group,
    };
    final typeColors = {
      'division': Colors.purple,
      'department': Colors.blue,
      'team': Colors.teal,
    };

    final unitType = unit['unit_type'] as String? ?? 'department';
    final color = typeColors[unitType] ?? Colors.grey;
    final icon = typeIcons[unitType] ?? Icons.folder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(left: depth * 24.0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          unit['name'] as String? ?? 'Unknown',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          unitType.toUpperCase(),
                          style: TextStyle(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.w600),
                        ),
                        if (unit['description'] != null &&
                            (unit['description'] as String).isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(unit['description'] as String,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ],
                    ),
                  ),
                  if (children.isNotEmpty)
                    Icon(Icons.arrow_drop_down, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
        ),
        if (children.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(left: depth * 24.0 + 20),
            child: Container(
              width: 2,
              height: 20,
              color: Colors.grey.shade300,
            ),
          ),
        ...children.map((child) => _buildOrgNode(child, depth + 1)),
      ],
    );
  }
}
