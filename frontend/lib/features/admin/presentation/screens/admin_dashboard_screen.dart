import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/employee_import/presentation/screens/employee_import_screen.dart';
import 'package:emp_manage_system/features/leave/presentation/screens/leave_screen.dart';
import 'package:emp_manage_system/features/tasks/presentation/screens/task_screen.dart';
import 'package:emp_manage_system/features/payroll/presentation/screens/payroll_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authStateProvider);

    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (user) => _buildContent(context, user),
    );
  }

  Widget _buildContent(BuildContext context, User? user) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Welcome, ${user?.name ?? 'Admin'}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your organization efficiently',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Admin Controls'),
                  const SizedBox(height: 12),
                  _buildAdminGrid(context),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Quick Stats'),
                  const SizedBox(height: 12),
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Recent Activity'),
                  const SizedBox(height: 12),
                  _buildActivityList(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildAdminGrid(BuildContext context) {
    final items = [
      _AdminCardData(Icons.people, 'Employees', Colors.blue, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EmployeeManagementScreen()),
        );
      }),
      _AdminCardData(Icons.upload_file, 'Bulk Import', Colors.teal, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EmployeeImportScreen()),
        );
      }),
      _AdminCardData(Icons.calendar_today, 'Attendance', Colors.orange, () {
        Navigator.of(context).pushNamed('/attendance');
      }),
      _AdminCardData(Icons.event_busy, 'Leaves', Colors.purple, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LeaveScreen()),
        );
      }),
      _AdminCardData(Icons.task_alt, 'Tasks', Colors.indigo, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskScreen()),
        );
      }),
      _AdminCardData(Icons.payments, 'Payroll', Colors.green, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PayrollScreen()),
        );
      }),
      _AdminCardData(Icons.bar_chart, 'Reports', Colors.red, () {}),
      _AdminCardData(Icons.settings, 'Settings', Colors.grey, () {}),
      _AdminCardData(
          Icons.security, 'Roles & Permissions', Colors.deepPurple, () {}),
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildAdminCard(context, items[index]),
    );
  }

  Widget _buildAdminCard(BuildContext context, _AdminCardData item) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [
                item.color.withOpacity(0.08),
                item.color.withOpacity(0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 30, color: item.color),
              const SizedBox(height: 8),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: item.color,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
            child:
                _buildStatCard('128', 'Employees', Icons.people, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(
                '12', 'On Leave', Icons.event_busy, Colors.orange)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(
                '45', 'Active Tasks', Icons.task_alt, Colors.green)),
      ],
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    final activities = [
      _ActivityData(Icons.check_circle, 'New employee onboarded', '2 hours ago',
          Colors.green),
      _ActivityData(
          Icons.edit, 'Payroll updated for March', '5 hours ago', Colors.blue),
      _ActivityData(Icons.upload, 'Bulk import: 25 employees added',
          '1 day ago', Colors.teal),
      _ActivityData(Icons.event_busy, 'Leave approved for John', '1 day ago',
          Colors.orange),
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: activities
            .map((a) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: a.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(a.icon, color: a.color, size: 18),
                  ),
                  title: Text(a.title, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(a.time,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ))
            .toList(),
      ),
    );
  }
}

class _AdminCardData {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  _AdminCardData(this.icon, this.title, this.color, this.onTap);
}

class _ActivityData {
  final IconData icon;
  final String title;
  final String time;
  final Color color;
  _ActivityData(this.icon, this.title, this.time, this.color);
}

class EmployeeManagementScreen extends StatelessWidget {
  const EmployeeManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EmployeeImportScreen()),
              );
            },
            tooltip: 'Bulk Import',
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Employee list coming soon'),
            SizedBox(height: 8),
            Text('Use Bulk Import to add employees via CSV/Excel'),
          ],
        ),
      ),
    );
  }
}
