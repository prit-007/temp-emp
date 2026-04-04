import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_balance.dart';
import 'package:emp_manage_system/features/leave/data/models/leave_request.dart';
import 'package:emp_manage_system/features/leave/presentation/providers/leave_provider.dart';

class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(leaveBalancesProvider);
    final requestsAsync = ref.watch(myLeaveRequestsProvider);
    final leaveTypesAsync = ref.watch(leaveTypesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Management'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(leaveBalancesProvider);
              ref.invalidate(myLeaveRequestsProvider);
              ref.invalidate(leaveTypesProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showApplyLeaveDialog(context, ref, leaveTypesAsync),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Apply Leave', style: TextStyle(color: Colors.white)),
      ),
      body: balancesAsync.when(
        loading: () => _buildShimmerLoading(context),
        error: (error, stack) {
          final appError = ErrorHandler().handleError(error, stack);
          return ErrorStateWidget(
            message: appError.message,
            onRetry: () => ref.invalidate(leaveBalancesProvider),
          );
        },
        data: (balances) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle(context, 'Leave Balance'),
                const SizedBox(height: AppTheme.spacingMd),
                if (balances.isEmpty)
                  EmptyState(
                    icon: Icons.account_balance_wallet,
                    title: 'No leave balances',
                    message: 'Contact your admin to set up leave types',
                  )
                else
                  ...balances
                      .map((balance) => _buildBalanceCard(context, balance)),
                const SizedBox(height: AppTheme.spacingLg),
                _buildSectionTitle(context, 'My Leave Requests'),
                const SizedBox(height: AppTheme.spacingMd),
                requestsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) {
                    final appError = ErrorHandler().handleError(error, stack);
                    return ErrorStateWidget(
                      message: appError.message,
                      onRetry: () => ref.invalidate(myLeaveRequestsProvider),
                    );
                  },
                  data: (requests) {
                    if (requests.isEmpty) {
                      return EmptyState(
                        icon: Icons.event_busy,
                        title: 'No leave requests',
                        message: 'Tap the button below to apply for leave',
                      );
                    }
                    return Column(
                      children: requests
                          .map((request) =>
                              _buildRequestCard(context, ref, request))
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
            child: Column(
              children: List.generate(
                3,
                (index) => Card(
                  margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                                width: 120, height: 16, color: Colors.white),
                            Container(
                                width: 80, height: 16, color: Colors.white),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        Container(
                            width: double.infinity,
                            height: 8,
                            color: Colors.white),
                        const SizedBox(height: AppTheme.spacing2xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(
                            4,
                            (i) => Container(
                                width: 40, height: 30, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, LeaveBalance balance) {
    final theme = Theme.of(context);
    final usagePercent = balance.totalAvailable > 0
        ? balance.used / balance.totalAvailable
        : 0.0;

    return CustomCard(
      variant: CustomCardVariant.elevated,
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  balance.leaveTypeName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusBadge(
                label: '${balance.available.toStringAsFixed(1)} available',
                variant: balance.available > 0
                    ? StatusBadgeVariant.success
                    : StatusBadgeVariant.error,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingSm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            child: LinearProgressIndicator(
              value: usagePercent,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                usagePercent > 0.8
                    ? AppTheme.errorColor
                    : AppTheme.primaryColor,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBalanceStat(
                  'Total',
                  balance.totalAvailable.toStringAsFixed(1),
                  AppTheme.infoColor,
                  context),
              _buildBalanceStat('Used', balance.used.toStringAsFixed(1),
                  AppTheme.errorColor, context),
              _buildBalanceStat('Pending', balance.pending.toStringAsFixed(1),
                  AppTheme.warningColor, context),
              _buildBalanceStat(
                  'Available',
                  balance.available.toStringAsFixed(1),
                  AppTheme.successColor,
                  context),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOut);
  }

  Widget _buildBalanceStat(
      String label, String value, Color color, BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(
      BuildContext context, WidgetRef ref, LeaveRequest request) {
    final statusVariant = _statusToVariant(request.status);

    return Dismissible(
      key: Key(request.id),
      direction: request.status == 'pending'
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: AppTheme.errorColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: const Icon(Icons.cancel, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (request.status != 'pending') return false;
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cancel Leave Request'),
                content: const Text(
                    'Are you sure you want to cancel this leave request?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('No'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                    ),
                    child: const Text('Yes, Cancel'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (direction) async {
        try {
          await ref.read(leaveServiceProvider).cancelLeaveRequest(request.id);
          ref.invalidate(myLeaveRequestsProvider);
          ref.invalidate(leaveBalancesProvider);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Leave request cancelled'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        } catch (e, stack) {
          if (context.mounted) {
            final error = ErrorHandler().handleError(e, stack);
            context.showError(error);
          }
        }
      },
      child: CustomCard(
        variant: CustomCardVariant.outlined,
        margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
        padding: const EdgeInsets.all(AppTheme.spacingSm),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: AppTheme.spacingSm),
          leading: Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: _statusToColor(request.status),
              borderRadius: BorderRadius.circular(AppTheme.radiusXs),
            ),
          ),
          title: Text(
            request.leaveTypeId,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                '${DateFormat('MMM d').format(request.startDate)} - ${DateFormat('MMM d').format(request.endDate)} (${request.daysRequested.toStringAsFixed(1)} days)',
              ),
              if (request.reason.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  request.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            ],
          ),
          trailing: StatusBadge(
            label: request.status.toUpperCase(),
            variant: statusVariant,
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.1, duration: 300.ms, curve: Curves.easeOut);
  }

  StatusBadgeVariant _statusToVariant(String status) {
    switch (status) {
      case 'approved':
        return StatusBadgeVariant.success;
      case 'rejected':
        return StatusBadgeVariant.error;
      case 'pending':
        return StatusBadgeVariant.warning;
      case 'cancelled':
        return StatusBadgeVariant.neutral;
      default:
        return StatusBadgeVariant.neutral;
    }
  }

  Color _statusToColor(String status) {
    switch (status) {
      case 'approved':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.errorColor;
      case 'pending':
        return AppTheme.warningColor;
      case 'cancelled':
        return AppTheme.textSecondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  void _showApplyLeaveDialog(BuildContext context, WidgetRef ref,
      AsyncValue<List<Map<String, dynamic>>> leaveTypesAsync) {
    DateTime? startDate;
    DateTime? endDate;
    String? selectedLeaveType;
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Apply for Leave'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  leaveTypesAsync.when(
                    loading: () => const SizedBox(
                      height: 40,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stack) {
                      final appError = ErrorHandler().handleError(error, stack);
                      return Text('Error: ${appError.message}');
                    },
                    data: (leaveTypes) {
                      if (selectedLeaveType == null && leaveTypes.isNotEmpty) {
                        selectedLeaveType = leaveTypes.first['id']?.toString();
                      }
                      return DropdownButtonFormField<String>(
                        value: selectedLeaveType,
                        decoration:
                            const InputDecoration(labelText: 'Leave Type'),
                        items: leaveTypes
                            .map((type) => DropdownMenuItem(
                                  value: type['id']?.toString(),
                                  child: Text(type['name']?.toString() ??
                                      type['leave_type_name']?.toString() ??
                                      'Unknown'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedLeaveType = value);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => startDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration:
                          const InputDecoration(labelText: 'Start Date'),
                      child: Text(
                        startDate != null
                            ? DateFormat('MMM d, yyyy').format(startDate!)
                            : 'Select date',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate ?? DateTime.now(),
                        firstDate: startDate ?? DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => endDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'End Date'),
                      child: Text(
                        endDate != null
                            ? DateFormat('MMM d, yyyy').format(endDate!)
                            : 'Select date',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  TextFormField(
                    controller: reasonController,
                    decoration: const InputDecoration(labelText: 'Reason'),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a reason';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (startDate == null || endDate == null) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Please select start and end dates'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                  return;
                }
                if (selectedLeaveType == null) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Please select a leave type'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                  return;
                }

                Navigator.of(ctx).pop();

                try {
                  final request = LeaveRequestRequest(
                    leaveTypeId: selectedLeaveType!,
                    startDate: DateFormat('yyyy-MM-dd').format(startDate!),
                    endDate: DateFormat('yyyy-MM-dd').format(endDate!),
                    reason: reasonController.text.trim(),
                  );
                  await ref.read(createLeaveRequestProvider(request).future);
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Leave request submitted successfully'),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  }
                } catch (e, stack) {
                  if (context.mounted) {
                    final error = ErrorHandler().handleError(e, stack);
                    context.showError(error);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor),
              child:
                  const Text('Submit', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
