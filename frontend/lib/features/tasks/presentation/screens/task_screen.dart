import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:appflowy_board/appflowy_board.dart';
import 'package:emp_manage_system/core/theme/app_theme.dart';
import 'package:emp_manage_system/features/tasks/data/models/task_model.dart';
import 'package:emp_manage_system/features/tasks/presentation/providers/task_provider.dart';

extension HexColor on Color {
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

class TaskBoardItem extends AppFlowyGroupItem {
  final TaskModel task;

  TaskBoardItem(this.task);

  @override
  String get id => task.id;
}

class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({super.key});

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  late final AppFlowyBoardController _boardController;
  late final AppFlowyBoardScrollController _boardScrollController;
  bool _initialized = false;

  static const _columnIds = ['todo', 'in_progress', 'review', 'done'];
  static const _columnNames = {
    'todo': 'To Do',
    'in_progress': 'In Progress',
    'review': 'Review',
    'done': 'Done',
  };
  static const _columnColors = {
    'todo': AppTheme.infoColor,
    'in_progress': AppTheme.warningColor,
    'review': AppTheme.accentColor,
    'done': AppTheme.successColor,
  };
  static const _columnIcons = {
    'todo': Icons.checklist_rounded,
    'in_progress': Icons.pending_rounded,
    'review': Icons.visibility_rounded,
    'done': Icons.check_circle_rounded,
  };

  @override
  void initState() {
    super.initState();
    _boardController = AppFlowyBoardController(
      onMoveGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {},
      onMoveGroupItem: (groupId, fromIndex, toIndex) {
        _onReorderWithinGroup(groupId, fromIndex, toIndex);
      },
      onMoveGroupItemToGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {
        _onMoveToGroup(fromGroupId, fromIndex, toGroupId, toIndex);
      },
    );
    _boardScrollController = AppFlowyBoardScrollController();
  }

  @override
  void dispose() {
    _boardController.dispose();
    super.dispose();
  }

  void _buildBoardFromTasks(List<TaskModel> tasks) {
    _boardController.clear();

    for (final columnId in _columnIds) {
      final columnTasks = tasks.where((t) => t.status == columnId).toList();
      _boardController.addGroup(AppFlowyGroupData(
        id: columnId,
        name: _columnNames[columnId]!,
        items: columnTasks.map((t) => TaskBoardItem(t)).toList(),
      ));
    }
  }

  void _onReorderWithinGroup(String groupId, int fromIndex, int toIndex) {
    final group = _boardController.getGroupController(groupId);
    if (group == null) return;
    group.move(fromIndex, toIndex);
  }

  Future<void> _onMoveToGroup(
      String fromGroupId, int fromIndex, String toGroupId, int toIndex) async {
    final fromGroup = _boardController.getGroupController(fromGroupId);
    final toGroup = _boardController.getGroupController(toGroupId);

    if (fromGroup == null || toGroup == null) return;
    if (fromIndex >= fromGroup.items.length) return;

    final item = fromGroup.items[fromIndex] as TaskBoardItem;
    final taskId = item.task.id;

    try {
      fromGroup.removeAt(fromIndex);

      final updatedTask = item.task.copyWith(status: toGroupId);
      final updatedItem = TaskBoardItem(updatedTask);

      final insertIndex = toIndex.clamp(0, toGroup.items.length);
      toGroup.insert(insertIndex, updatedItem);

      await ref.read(taskServiceProvider).updateTaskStatus(taskId, toGroupId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to move task: $e')),
        );
      }
      ref.invalidate(myTasksProvider);
    }
  }

  Future<void> _createTask({
    required String title,
    required String assignedTo,
    String? description,
    String? priority,
    String? deadline,
    double? estimatedHours,
    String? category,
  }) async {
    try {
      final service = ref.read(taskServiceProvider);
      await service.createTask(CreateTaskRequest(
        title: title,
        assignedTo: assignedTo,
        description: description,
        priority: priority,
        deadline: deadline,
        estimatedHours: estimatedHours,
        category: category,
      ));
      ref.invalidate(myTasksProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create task: $e')),
        );
      }
    }
  }

  Future<void> _logTime(String taskId, double hours) async {
    try {
      await ref.read(taskServiceProvider).logTime(taskId, hours);
      ref.invalidate(myTasksProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Time logged successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to log time: $e')),
        );
      }
    }
  }

  Future<void> _deleteTask(String taskId) async {
    try {
      await ref.read(taskServiceProvider).deleteTask(taskId);
      ref.invalidate(myTasksProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete task: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tasksAsync = ref.watch(myTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.invalidate(myTasksProvider);
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showAddTaskDialog(context);
            },
            tooltip: 'Add Task',
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.invalidate(myTasksProvider);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (tasks) {
          if (!_initialized) {
            _initialized = true;
            _buildBoardFromTasks(tasks);
          }

          final config = AppFlowyBoardConfig(
            groupBackgroundColor: isDark
                ? HexColor.fromHex('#1E1E2E')
                : HexColor.fromHex('#F7F8FC'),
            stretchGroupHeight: false,
            groupCornerRadius: 12,
            groupBodyPadding: const EdgeInsets.symmetric(horizontal: 8),
            groupHeaderPadding: const EdgeInsets.symmetric(horizontal: 12),
          );

          return Padding(
            padding: const EdgeInsets.all(16),
            child: AppFlowyBoard(
              controller: _boardController,
              boardScrollController: _boardScrollController,
              config: config,
              groupConstraints: const BoxConstraints.tightFor(width: 300),
              headerBuilder: (context, columnData) {
                return _buildHeader(context, columnData, config);
              },
              cardBuilder: (context, group, groupItem) {
                return AppFlowyGroupCard(
                  key: ValueKey(groupItem.id),
                  child: _buildCard(context, groupItem),
                );
              },
              footerBuilder: (context, columnData) {
                return _buildFooter(context, columnData, config);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppFlowyGroupData columnData,
      AppFlowyBoardConfig config) {
    final color = _columnColors[columnData.id] ?? Colors.grey;

    return AppFlowyGroupHeader(
      icon: Icon(_columnIcons[columnData.id] ?? Icons.task,
          size: 20, color: color),
      title: Text(
        columnData.headerData.groupName,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
      addIcon: const Icon(Icons.add, size: 18),
      moreIcon: const Icon(Icons.more_horiz, size: 18),
      height: 48,
      margin: config.groupHeaderPadding,
      onAddButtonClick: () =>
          _showAddTaskDialog(context, defaultStatus: columnData.id),
      onMoreButtonClick: () {},
    );
  }

  Widget _buildCard(BuildContext context, AppFlowyGroupItem item) {
    if (item is TaskBoardItem) {
      return _TaskCard(
        task: item.task,
        onDelete: () => _deleteTask(item.task.id),
        onLogTime: (hours) => _logTime(item.task.id, hours),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildFooter(BuildContext context, AppFlowyGroupData columnData,
      AppFlowyBoardConfig config) {
    return AppFlowyGroupFooter(
      icon: const Icon(Icons.add, size: 18),
      title: const Text('Add Task'),
      height: 44,
      margin: config.groupBodyPadding,
      onAddButtonClick: () =>
          _showAddTaskDialog(context, defaultStatus: columnData.id),
    );
  }

  void _showAddTaskDialog(BuildContext context, {String? defaultStatus}) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final hoursController = TextEditingController();
    final categoryController = TextEditingController();
    final assignedToController = TextEditingController();
    String selectedPriority = 'medium';
    DateTime? selectedDeadline;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: assignedToController,
                  decoration: const InputDecoration(
                    labelText: 'Assigned To (Employee ID) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                    DropdownMenuItem(
                        value: 'critical', child: Text('Critical')),
                  ],
                  onChanged: (val) {
                    setDialogState(() => selectedPriority = val!);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Estimated Hours',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDeadline = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Deadline',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      selectedDeadline != null
                          ? DateFormat('yyyy-MM-dd').format(selectedDeadline!)
                          : 'Select date',
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) return;
                if (assignedToController.text.trim().isEmpty) return;

                double? hours;
                if (hoursController.text.isNotEmpty) {
                  hours = double.tryParse(hoursController.text);
                }

                Navigator.of(ctx).pop();

                await _createTask(
                  title: titleController.text.trim(),
                  description: descController.text.trim().isEmpty
                      ? null
                      : descController.text.trim(),
                  assignedTo: assignedToController.text.trim(),
                  priority: selectedPriority,
                  deadline: selectedDeadline != null
                      ? DateFormat('yyyy-MM-dd').format(selectedDeadline!)
                      : null,
                  estimatedHours: hours,
                  category: categoryController.text.trim().isEmpty
                      ? null
                      : categoryController.text.trim(),
                );
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onDelete;
  final Function(double hours) onLogTime;

  const _TaskCard({
    required this.task,
    required this.onDelete,
    required this.onLogTime,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorityColors = {
      'critical': AppTheme.errorColor,
      'high': AppTheme.warningColor,
      'medium': AppTheme.infoColor,
      'low': Colors.grey,
    };

    final priorityColor = priorityColors[task.priority] ?? Colors.grey;
    final progress = task.estimatedHours > 0
        ? (task.spentHours / task.estimatedHours).clamp(0.0, 1.0)
        : 0.0;
    final isOverdue =
        task.deadline != null && task.deadline!.isBefore(DateTime.now());
    final isDueSoon = task.deadline != null &&
        !isOverdue &&
        task.deadline!.isBefore(DateTime.now().add(const Duration(days: 2)));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Material(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(10),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _showTaskDetails(context),
          onLongPress: () => _showQuickActions(context),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task.priority.toUpperCase(),
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (task.category.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isDark
                                  ? AppTheme.accentColor
                                  : AppTheme.primaryColor)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          task.category,
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.accentColor
                                : AppTheme.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (isOverdue) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.error,
                          size: 14, color: AppTheme.errorColor),
                    ] else if (isDueSoon) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.warning_amber,
                          size: 14, color: AppTheme.warningColor),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  task.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    task.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.15),
                      child: Text(
                        _getInitials(task.assignedTo),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        task.assignedTo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (task.deadline != null) ...[
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: isOverdue
                            ? AppTheme.errorColor
                            : isDueSoon
                                ? AppTheme.warningColor
                                : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d').format(task.deadline!),
                        style: TextStyle(
                          fontSize: 11,
                          color: isOverdue
                              ? AppTheme.errorColor
                              : isDueSoon
                                  ? AppTheme.warningColor
                                  : Colors.grey,
                          fontWeight:
                              isOverdue ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ],
                ),
                if (task.estimatedHours > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor:
                          isDark ? Colors.grey[800] : Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress >= 1.0
                            ? AppTheme.successColor
                            : progress > 0.7
                                ? AppTheme.warningColor
                                : AppTheme.primaryColor,
                      ),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${task.spentHours}h / ${task.estimatedHours}h',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: progress >= 1.0
                              ? AppTheme.successColor
                              : AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
        .split(RegExp(r'(?=[A-Z])'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 1).toUpperCase();
  }

  void _showTaskDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _TaskDetailsSheet(
        task: task,
        onLogTime: onLogTime,
        onDelete: onDelete,
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Log Time'),
              onTap: () {
                Navigator.of(ctx).pop();
                _showLogTimeDialog(context);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.delete_outline, color: AppTheme.errorColor),
              title: const Text('Delete Task',
                  style: TextStyle(color: AppTheme.errorColor)),
              onTap: () {
                Navigator.of(ctx).pop();
                _confirmDelete(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLogTimeDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Time'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Hours',
            border: OutlineInputBorder(),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final hours = double.tryParse(controller.text);
              if (hours != null && hours > 0) {
                Navigator.of(ctx).pop();
                onLogTime(hours);
              }
            },
            child: const Text('Log'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _TaskDetailsSheet extends StatelessWidget {
  final TaskModel task;
  final Function(double hours) onLogTime;
  final VoidCallback onDelete;

  const _TaskDetailsSheet({
    required this.task,
    required this.onLogTime,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final priorityColors = {
      'critical': AppTheme.errorColor,
      'high': AppTheme.warningColor,
      'medium': AppTheme.infoColor,
      'low': Colors.grey,
    };
    final priorityColor = priorityColors[task.priority] ?? Colors.grey;
    final progress = task.estimatedHours > 0
        ? (task.spentHours / task.estimatedHours).clamp(0.0, 1.0)
        : 0.0;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task.priority.toUpperCase(),
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (task.category.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isDark
                                  ? AppTheme.accentColor
                                  : AppTheme.primaryColor)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          task.category,
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.accentColor
                                : AppTheme.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    task.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _DetailRow(
                  icon: Icons.person_outline,
                  label: 'Assigned To',
                  value: task.assignedTo,
                ),
                _DetailRow(
                  icon: Icons.calendar_today,
                  label: 'Deadline',
                  value: task.deadline != null
                      ? DateFormat('MMM d, yyyy').format(task.deadline!)
                      : 'No deadline',
                ),
                _DetailRow(
                  icon: Icons.access_time,
                  label: 'Created',
                  value: DateFormat('MMM d, yyyy').format(task.createdAt),
                ),
                _DetailRow(
                  icon: Icons.flag_outlined,
                  label: 'Status',
                  value: task.status.toUpperCase().replaceAll('_', ' '),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor:
                        isDark ? Colors.grey[800] : Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progress >= 1.0
                          ? AppTheme.successColor
                          : AppTheme.primaryColor,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${task.spentHours}h spent of ${task.estimatedHours}h estimated',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: progress >= 1.0
                            ? AppTheme.successColor
                            : AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showLogTimeDialog(context);
                        },
                        icon: const Icon(Icons.access_time, size: 18),
                        label: const Text('Log Time'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _confirmDelete(context);
                        },
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorColor,
                          side: const BorderSide(color: AppTheme.errorColor),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogTimeDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Time'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Hours',
            border: OutlineInputBorder(),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final hours = double.tryParse(controller.text);
              if (hours != null && hours > 0) {
                Navigator.of(ctx).pop();
                onLogTime(hours);
              }
            },
            child: const Text('Log'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
