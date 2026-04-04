import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/leave/presentation/screens/leave_screen.dart';
import 'package:emp_manage_system/features/tasks/presentation/screens/task_screen.dart';

class ManagerDashboardScreen extends ConsumerStatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  ConsumerState<ManagerDashboardScreen> createState() =>
      _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState
    extends ConsumerState<ManagerDashboardScreen> {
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
            expandedHeight: 160,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.teal.shade700,
                      Colors.teal.shade500,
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
                          'Team Dashboard',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Welcome, ${user?.name ?? 'Manager'}',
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
                  _buildSectionTitle('Team Management'),
                  const SizedBox(height: 12),
                  _buildManagerGrid(context),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Team Overview'),
                  const SizedBox(height: 12),
                  _buildTeamStatsRow(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Pending Approvals'),
                  const SizedBox(height: 12),
                  _buildPendingList(),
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
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildManagerGrid(BuildContext context) {
    final items = [
      _ManagerCardData(Icons.task_alt, 'Team Tasks', Colors.blue, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskScreen()),
        );
      }),
      _ManagerCardData(Icons.event_busy, 'Approve Leaves', Colors.orange, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LeaveScreen()),
        );
      }),
      _ManagerCardData(Icons.location_on, 'Team Map', Colors.teal, () {}),
      _ManagerCardData(Icons.assessment, 'Team Reports', Colors.purple, () {}),
      _ManagerCardData(Icons.group, 'My Team', Colors.indigo, () {}),
      _ManagerCardData(Icons.notifications, 'Notifications', Colors.red, () {}),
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
      itemBuilder: (context, index) => _buildManagerCard(context, items[index]),
    );
  }

  Widget _buildManagerCard(BuildContext context, _ManagerCardData item) {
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
                item.color.withOpacity(0.02)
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
                    color: item.color),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamStatsRow() {
    return Row(
      children: [
        Expanded(
            child:
                _buildStatCard('15', 'Team Members', Icons.group, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(
                '3', 'On Leave', Icons.event_busy, Colors.orange)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(
                '8', 'Active Tasks', Icons.task_alt, Colors.green)),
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
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildPendingList() {
    final pending = [
      _PendingData('John Doe', 'Sick Leave', 'Jan 15-17', Colors.orange),
      _PendingData('Jane Smith', 'Casual Leave', 'Jan 20', Colors.blue),
      _PendingData('Bob Wilson', 'Task Review', 'Bug Fix #234', Colors.purple),
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: pending.map((p) {
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(p.icon, color: p.color, size: 18),
            ),
            title: Text(p.name, style: const TextStyle(fontSize: 14)),
            subtitle: Text('${p.type} - ${p.detail}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                    icon:
                        const Icon(Icons.check, color: Colors.green, size: 20),
                    onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.close, color: Colors.red, size: 20),
                    onPressed: () {}),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ManagerCardData {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  _ManagerCardData(this.icon, this.title, this.color, this.onTap);
}

class _PendingData {
  final String name;
  final String type;
  final String detail;
  final Color color;
  IconData get icon {
    if (type.contains('Leave')) return Icons.event_busy;
    return Icons.task_alt;
  }

  _PendingData(this.name, this.type, this.detail, this.color);
}
