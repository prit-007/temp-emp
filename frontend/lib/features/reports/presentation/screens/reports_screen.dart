import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _summary;
  List<dynamic> _attendanceReport = [];
  List<dynamic> _leaveReport = [];
  List<dynamic> _payrollReport = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllReports();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllReports() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = ref.read(apiClientProvider);

      final summaryResp = await apiClient.get(ApiEndpoints.reportSummary);
      final attendanceResp = await apiClient.get(ApiEndpoints.reportAttendance);
      final leaveResp = await apiClient.get(ApiEndpoints.reportLeave);
      final payrollResp = await apiClient.get(ApiEndpoints.reportPayroll);

      setState(() {
        _summary = summaryResp.data['data'] as Map<String, dynamic>;
        _attendanceReport =
            (attendanceResp.data['data'] as List<dynamic>?) ?? [];
        _leaveReport = (leaveResp.data['data'] as List<dynamic>?) ?? [];
        _payrollReport = (payrollResp.data['data'] as List<dynamic>?) ?? [];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load reports: $e')),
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
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllReports,
            tooltip: 'Refresh',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Summary', icon: Icon(Icons.dashboard, size: 18)),
            Tab(text: 'Attendance', icon: Icon(Icons.access_time, size: 18)),
            Tab(text: 'Leave', icon: Icon(Icons.event_busy, size: 18)),
            Tab(text: 'Payroll', icon: Icon(Icons.payments, size: 18)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSummaryTab(),
                _buildAttendanceTab(),
                _buildLeaveTab(),
                _buildPayrollTab(),
              ],
            ),
    );
  }

  Widget _buildSummaryTab() {
    if (_summary == null) {
      return const Center(child: Text('No data available'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryGrid(),
          const SizedBox(height: 24),
          _buildSummaryChart(),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    final stats = [
      _StatCard('Total Employees', '${_summary!['total_employees']}',
          Icons.people, Colors.blue),
      _StatCard('Active Today', '${_summary!['active_today']}',
          Icons.check_circle, Colors.green),
      _StatCard('On Leave', '${_summary!['on_leave']}', Icons.event_busy,
          Colors.orange),
      _StatCard('Active Tasks', '${_summary!['active_tasks']}', Icons.task_alt,
          Colors.purple),
      _StatCard('Pending Leaves', '${_summary!['pending_leaves']}',
          Icons.pending, Colors.red),
      _StatCard('Total Payroll', '\$${_summary!['total_payroll'] ?? 0}',
          Icons.payments, Colors.teal),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) => _buildStatCard(stats[index]),
    );
  }

  Widget _buildStatCard(_StatCard stat) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(stat.icon, color: stat.color, size: 28),
            const SizedBox(height: 8),
            Text(
              stat.value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: stat.color),
            ),
            Text(stat.label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Today\'s Activity',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: (_summary!['active_today'] ?? 0).toDouble(),
                      title: 'Active',
                      color: Colors.green,
                      radius: 60,
                    ),
                    PieChartSectionData(
                      value: (_summary!['on_leave'] ?? 0).toDouble(),
                      title: 'On Leave',
                      color: Colors.orange,
                      radius: 60,
                    ),
                    PieChartSectionData(
                      value: ((_summary!['total_employees'] ?? 0) -
                              (_summary!['active_today'] ?? 0) -
                              (_summary!['on_leave'] ?? 0))
                          .toDouble()
                          .clamp(0, double.infinity),
                      title: 'Absent',
                      color: Colors.red,
                      radius: 60,
                    ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTab() {
    if (_attendanceReport.isEmpty) {
      return const Center(child: Text('No attendance data'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _attendanceReport.length,
      itemBuilder: (context, index) {
        final item = _attendanceReport[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text('Employee ${item['employee_id']}'),
            subtitle: Text(
                'Present: ${item['present_days'] ?? 0} | Total: ${item['total_days'] ?? 0}'),
            trailing: Text('${item['total_hours'] ?? 0}h'),
          ),
        );
      },
    );
  }

  Widget _buildLeaveTab() {
    if (_leaveReport.isEmpty) {
      return const Center(child: Text('No leave data'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _leaveReport.length,
      itemBuilder: (context, index) {
        final item = _leaveReport[index];
        final used = (item['used'] ?? 0).toDouble();
        final available = (item['available'] ?? 0).toDouble();
        final total = used + available;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Employee ${item['employee_id']}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: total > 0 ? used / total : 0,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(
                    used / total > 0.8 ? Colors.red : Colors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Used: ${used.toStringAsFixed(1)}'),
                    Text('Available: ${available.toStringAsFixed(1)}'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPayrollTab() {
    if (_payrollReport.isEmpty) {
      return const Center(child: Text('No payroll data'));
    }

    final totalPayroll = _payrollReport.fold<double>(
      0,
      (sum, item) => sum + ((item['net_pay'] ?? 0) as num).toDouble(),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Payroll',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(
                    '\$${NumberFormat('#,##0.00').format(totalPayroll)}',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _payrollReport.length,
            itemBuilder: (context, index) {
              final item = _payrollReport[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.payments)),
                  title: Text('Employee ${item['employee_id']}'),
                  subtitle: Text('Status: ${item['status'] ?? 'N/A'}'),
                  trailing: Text(
                    '\$${NumberFormat('#,##0.00').format(item['net_pay'] ?? 0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatCard {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  _StatCard(this.label, this.value, this.icon, this.color);
}
