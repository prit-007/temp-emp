import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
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
      error: (e, stack) {
        final error = ErrorHandler().handleError(e, stack);
        return ErrorStateWidget(
          message: error.message,
          onRetry: () => ref.invalidate(authStateProvider),
        );
      },
      data: (user) => _buildContent(context, user),
    );
  }

  Widget _buildContent(BuildContext context, User? user) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern app bar with gradient
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spacingSm),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back,',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.white.withOpacity(0.85),
                                    ),
                                  ),
                                  Text(
                                    user?.name ?? 'Admin',
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        Text(
                          'Manage your organization efficiently',
                          style: theme.textTheme.bodyMedium?.copyWith(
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

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Stats with StatCard
                  _buildSectionTitle(context, 'Quick Stats'),
                  const SizedBox(height: AppTheme.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Employees',
                          value: '128',
                          icon: Icons.people,
                          color: AppTheme.primaryColor,
                          trend: '+12%',
                          isPositiveTrend: true,
                        ).animate().fadeIn(duration: 400.ms).slideY(
                            begin: 0.2,
                            duration: 400.ms,
                            curve: Curves.easeOut),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: StatCard(
                          title: 'On Leave',
                          value: '12',
                          icon: Icons.event_busy,
                          color: AppTheme.warningColor,
                          trend: '-2%',
                          isPositiveTrend: false,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 100.ms)
                            .slideY(
                                begin: 0.2,
                                duration: 400.ms,
                                curve: Curves.easeOut),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: StatCard(
                          title: 'Active Tasks',
                          value: '45',
                          icon: Icons.task_alt,
                          color: AppTheme.successColor,
                          trend: '+8%',
                          isPositiveTrend: true,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 200.ms)
                            .slideY(
                                begin: 0.2,
                                duration: 400.ms,
                                curve: Curves.easeOut),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // Admin Controls
                  _buildSectionTitle(context, 'Admin Controls'),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildAdminGrid(context),
                  const SizedBox(height: AppTheme.spacingLg),

                  // Recent Activity
                  _buildSectionTitle(context, 'Recent Activity'),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildActivityList(context),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppTheme.textDark,
      ),
    );
  }

  Widget _buildAdminGrid(BuildContext context) {
    final items = [
      _AdminCardData(Icons.people, 'Employees', AppTheme.infoColor, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EmployeeManagementScreen()),
        );
      }),
      _AdminCardData(Icons.upload_file, 'Bulk Import', AppTheme.secondaryColor,
          () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EmployeeImportScreen()),
        );
      }),
      _AdminCardData(Icons.calendar_today, 'Attendance', AppTheme.accentColor,
          () {
        Navigator.of(context).pushNamed('/attendance');
      }),
      _AdminCardData(Icons.event_busy, 'Leaves', AppTheme.primaryDark, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LeaveScreen()),
        );
      }),
      _AdminCardData(Icons.task_alt, 'Tasks', AppTheme.primaryColor, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskScreen()),
        );
      }),
      _AdminCardData(Icons.payments, 'Payroll', AppTheme.successColor, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PayrollScreen()),
        );
      }),
      _AdminCardData(Icons.bar_chart, 'Reports', AppTheme.errorColor, () {}),
      _AdminCardData(Icons.settings, 'Settings', AppTheme.textSecondary, () {}),
      _AdminCardData(Icons.security, 'Roles', AppTheme.primaryDark, () {}),
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppTheme.spacingSm,
        mainAxisSpacing: AppTheme.spacingSm,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) =>
          _buildAdminCard(context, items[index], index),
    );
  }

  Widget _buildAdminCard(BuildContext context, _AdminCardData item, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: item.color.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: item.color.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingSm),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(item.icon, size: 28, color: item.color),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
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
    ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms).scale(
        begin: const Offset(0.9, 0.9), duration: 300.ms, curve: Curves.easeOut);
  }

  Widget _buildActivityList(BuildContext context) {
    final activities = [
      _ActivityData(Icons.check_circle, 'New employee onboarded', '2 hours ago',
          AppTheme.successColor),
      _ActivityData(Icons.edit, 'Payroll updated for March', '5 hours ago',
          AppTheme.infoColor),
      _ActivityData(Icons.upload, 'Bulk import: 25 employees added',
          '1 day ago', AppTheme.secondaryColor),
      _ActivityData(Icons.event_busy, 'Leave approved for John', '1 day ago',
          AppTheme.warningColor),
    ];

    return CustomCard(
      variant: CustomCardVariant.elevated,
      child: Column(
        children: activities
            .map((a) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingXs),
                    decoration: BoxDecoration(
                      color: a.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Icon(a.icon, color: a.color, size: 20),
                  ),
                  title: Text(a.title, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(a.time,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textSecondary),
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
    final theme = Theme.of(context);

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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.people_outline,
                    size: 64, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              Text(
                'Employee List Coming Soon',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                'Use Bulk Import to add employees via CSV/Excel',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              CustomButton(
                text: 'Bulk Import',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const EmployeeImportScreen()),
                  );
                },
                variant: CustomButtonVariant.primary,
                icon: Icons.upload_file,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
