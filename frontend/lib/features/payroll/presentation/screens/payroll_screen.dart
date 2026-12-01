import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/payroll/data/models/payroll_ledger_entry.dart';
import 'package:emp_manage_system/features/payroll/presentation/providers/payroll_provider.dart';

class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  DateTime _selectedMonth = DateTime.now();

  String get _monthKey {
    return '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ledgerAsync = ref.watch(payrollLedgerProvider(_monthKey));
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payroll - ${DateFormat('MMMM yyyy').format(_selectedMonth)}',
          style: const TextStyle(fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.invalidate(payrollLedgerProvider(_monthKey));
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _selectMonth();
            },
            tooltip: 'Select Month',
          ),
        ],
      ),
      body: ledgerAsync.when(
        data: (entries) => _buildLedgerList(entries),
        loading: () => _buildShimmerLoading(isDark),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text('Failed to load payroll: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.invalidate(payrollLedgerProvider(_monthKey));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(bool isDark) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonCardLoader(cardCount: 1, cardHeight: 120),
          SizedBox(height: 16),
          SkeletonListLoader(itemCount: 5),
        ],
      ),
    );
  }

  Widget _buildLedgerList(List<PayrollLedgerEntry> entries) {
    final theme = Theme.of(context);

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No payroll entries for ${DateFormat('MMMM yyyy').format(_selectedMonth)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Payroll will appear once processed',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ).animate().fadeIn().scale(),
      );
    }

    double totalEarnings = 0;
    double totalDeductions = 0;

    for (final entry in entries) {
      if (entry.isCredit) {
        totalEarnings += entry.amount;
      } else if (entry.isDeduction) {
        totalDeductions += entry.amount;
      }
    }

    final netPay = totalEarnings - totalDeductions;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Net Pay',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '₹${netPay.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(
                        'Earnings',
                        '₹${totalEarnings.toStringAsFixed(2)}',
                        AppTheme.successColor),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    _buildSummaryItem(
                        'Deductions',
                        '₹${totalDeductions.toStringAsFixed(2)}',
                        AppTheme.errorColor),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 500.ms).scale(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                'Breakdown',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${entries.length} entries',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: entries.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: entry.isCredit
                        ? AppTheme.successColor
                        : entry.isDeduction
                            ? AppTheme.errorColor
                            : AppTheme.warningColor,
                    child: Icon(
                      entry.isCredit
                          ? Icons.arrow_downward_rounded
                          : entry.isDeduction
                              ? Icons.arrow_upward_rounded
                              : Icons.undo_rounded,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(entry.description),
                  subtitle: Text(
                    '${entry.entryType.toUpperCase()} • ${entry.status}',
                    style: TextStyle(
                      color: entry.isApproved
                          ? AppTheme.successColor
                          : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    '${entry.isCredit ? '+' : '-'}₹${entry.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: entry.isCredit
                          ? AppTheme.successColor
                          : AppTheme.errorColor,
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: (200 + index * 50).ms)
                  .slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(
              color: color, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Future<void> _selectMonth() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (picked != null) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
      ref.invalidate(payrollLedgerProvider(_monthKey));
    }
  }
}
