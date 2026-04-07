import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/features/shifts/presentation/providers/shift_provider.dart';
import 'package:emp_manage_system/features/shifts/data/models/shift.dart';

class ShiftManagementScreen extends ConsumerStatefulWidget {
  const ShiftManagementScreen({super.key});

  @override
  ConsumerState<ShiftManagementScreen> createState() =>
      _ShiftManagementScreenState();
}

class _ShiftManagementScreenState extends ConsumerState<ShiftManagementScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(shiftServiceProvider));
  }

  @override
  Widget build(BuildContext context) {
    final shiftsAsync = ref.watch(shiftsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shift Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(shiftsProvider),
          ),
        ],
      ),
      body: shiftsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(shiftsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (shifts) =>
            shifts.isEmpty ? _buildEmptyState() : _buildShiftList(shifts),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showShiftDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Shift'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No shifts configured',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Add shifts to define work schedules',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftList(List<Shift> shifts) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: shifts.length,
      itemBuilder: (context, index) {
        final shift = shifts[index];
        return _buildShiftCard(shift);
      },
    );
  }

  Widget _buildShiftCard(Shift shift) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(shift.color),
          child: const Icon(Icons.schedule, color: Colors.white),
        ),
        title: Text(shift.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Code: ${shift.code}'),
            Text(
              '${shift.startTime} - ${shift.endTime}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showShiftDialog(context, shift: shift);
            } else if (value == 'delete') {
              _confirmDelete(shift);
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

  Color _parseColor(String colorStr) {
    try {
      final hex = colorStr.replaceFirst('#', '');
      return Color(int.parse('0xFF$hex'));
    } catch (e) {
      return Colors.blue;
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _showShiftDialog(BuildContext context, {Shift? shift}) async {
    final nameController = TextEditingController(text: shift?.name ?? '');
    final codeController = TextEditingController(text: shift?.code ?? '');
    final descriptionController =
        TextEditingController(text: shift?.description ?? '');
    TimeOfDay startTime = shift != null
        ? _parseTime(shift.startTime)
        : const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = shift != null
        ? _parseTime(shift.endTime)
        : const TimeOfDay(hour: 17, minute: 0);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(shift == null ? 'Add Shift' : 'Edit Shift'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                      labelText: 'Shift Name', hintText: 'e.g., Morning Shift'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(
                      labelText: 'Shift Code', hintText: 'e.g., MOR'),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start Time'),
                  trailing: Text(_formatTime(startTime)),
                  onTap: () async {
                    final time = await showTimePicker(
                        context: context, initialTime: startTime);
                    if (time != null) setState(() => startTime = time);
                  },
                ),
                ListTile(
                  title: const Text('End Time'),
                  trailing: Text(_formatTime(endTime)),
                  onTap: () async {
                    final time = await showTimePicker(
                        context: context, initialTime: endTime);
                    if (time != null) setState(() => endTime = time);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                      labelText: 'Description (Optional)'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    codeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name and code are required')),
                  );
                  return;
                }

                final service = ref.read(shiftServiceProvider);
                try {
                  if (shift == null) {
                    await service.createShift(
                      name: nameController.text,
                      code: codeController.text,
                      startTime: _formatTime(startTime),
                      endTime: _formatTime(endTime),
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                    );
                  } else {
                    await service.updateShift(shift.id, {
                      'name': nameController.text,
                      'code': codeController.text,
                      'start_time': _formatTime(startTime),
                      'end_time': _formatTime(endTime),
                      'description': descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                    });
                  }
                  ref.invalidate(shiftsProvider);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              child: Text(shift == null ? 'Create' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Shift shift) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shift'),
        content: Text('Are you sure you want to delete "${shift.name}"?'),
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
        final service = ref.read(shiftServiceProvider);
        await service.deleteShift(shift.id);
        ref.invalidate(shiftsProvider);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error deleting shift: $e')));
        }
      }
    }
  }
}
