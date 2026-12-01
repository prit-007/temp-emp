import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/features/branches/presentation/providers/branch_provider.dart';
import 'package:emp_manage_system/features/branches/data/models/branch.dart';

class BranchManagementScreen extends ConsumerStatefulWidget {
  const BranchManagementScreen({super.key});

  @override
  ConsumerState<BranchManagementScreen> createState() =>
      _BranchManagementScreenState();
}

class _BranchManagementScreenState
    extends ConsumerState<BranchManagementScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(branchServiceProvider));
  }

  @override
  Widget build(BuildContext context) {
    final branchesAsync = ref.watch(branchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Branch Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(branchesProvider),
          ),
        ],
      ),
      body: branchesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(branchesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (branches) =>
            branches.isEmpty ? _buildEmptyState() : _buildBranchList(branches),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBranchDialog(context),
        icon: const Icon(Icons.add_location),
        label: const Text('Add Branch'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No branches configured',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Add branches for location tracking',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchList(List<Branch> branches) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: branches.length,
      itemBuilder: (context, index) {
        final branch = branches[index];
        return _buildBranchCard(branch);
      },
    );
  }

  Widget _buildBranchCard(Branch branch) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: branch.isHeadquarters ? Colors.amber : Colors.green,
          child: Icon(
            branch.isHeadquarters ? Icons.star : Icons.location_on,
            color: Colors.white,
          ),
        ),
        title: Text(branch.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (branch.code != null) Text('Code: ${branch.code}'),
            if (branch.city != null)
              Text('${branch.city}, ${branch.state ?? ''}'),
            Text('Radius: ${branch.radiusMeters.toInt()}m'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showBranchDialog(context, branch: branch);
            } else if (value == 'delete') {
              _confirmDelete(branch);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Future<void> _showBranchDialog(BuildContext context, {Branch? branch}) async {
    final nameController = TextEditingController(text: branch?.name ?? '');
    final codeController = TextEditingController(text: branch?.code ?? '');
    final addressController =
        TextEditingController(text: branch?.address ?? '');
    final cityController = TextEditingController(text: branch?.city ?? '');
    final stateController = TextEditingController(text: branch?.state ?? '');
    final phoneController = TextEditingController(text: branch?.phone ?? '');
    final radiusController = TextEditingController(
      text: branch?.radiusMeters.toInt().toString() ?? '100',
    );
    bool isHQ = branch?.isHeadquarters ?? false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(branch == null ? 'Add Branch' : 'Edit Branch'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Branch Name *')),
                const SizedBox(height: 12),
                TextField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Code')),
                const SizedBox(height: 12),
                TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    maxLines: 2),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: TextField(
                            controller: cityController,
                            decoration:
                                const InputDecoration(labelText: 'City'))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: TextField(
                            controller: stateController,
                            decoration:
                                const InputDecoration(labelText: 'State'))),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                TextField(
                    controller: radiusController,
                    decoration: const InputDecoration(
                        labelText: 'Geofence Radius (meters)'),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Headquarters'),
                  value: isHQ,
                  onChanged: (v) => setState(() => isHQ = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Name is required')));
                  return;
                }

                final service = ref.read(branchServiceProvider);
                try {
                  if (branch == null) {
                    await service.createBranch(
                      name: nameController.text,
                      code: codeController.text.isEmpty
                          ? null
                          : codeController.text,
                      address: addressController.text.isEmpty
                          ? null
                          : addressController.text,
                      city: cityController.text.isEmpty
                          ? null
                          : cityController.text,
                      state: stateController.text.isEmpty
                          ? null
                          : stateController.text,
                      phone: phoneController.text.isEmpty
                          ? null
                          : phoneController.text,
                      radiusMeters:
                          double.tryParse(radiusController.text) ?? 100,
                      isHeadquarters: isHQ,
                    );
                  } else {
                    await service.updateBranch(branch.id, {
                      'name': nameController.text,
                      'code': codeController.text.isEmpty
                          ? null
                          : codeController.text,
                      'address': addressController.text.isEmpty
                          ? null
                          : addressController.text,
                      'city': cityController.text.isEmpty
                          ? null
                          : cityController.text,
                      'state': stateController.text.isEmpty
                          ? null
                          : stateController.text,
                      'phone': phoneController.text.isEmpty
                          ? null
                          : phoneController.text,
                      'radius_meters':
                          double.tryParse(radiusController.text) ?? 100,
                      'is_headquarters': isHQ,
                    });
                  }
                  ref.invalidate(branchesProvider);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              child: Text(branch == null ? 'Create' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Branch branch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Branch'),
        content: Text('Are you sure you want to delete "${branch.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final service = ref.read(branchServiceProvider);
        await service.deleteBranch(branch.id);
        ref.invalidate(branchesProvider);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}
