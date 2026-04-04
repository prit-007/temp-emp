import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/employee_import/presentation/screens/employee_import_screen.dart';
import 'package:emp_manage_system/features/leave/presentation/screens/leave_screen.dart';
import 'package:emp_manage_system/features/tasks/presentation/screens/task_screen.dart';
import 'package:emp_manage_system/features/payroll/presentation/screens/payroll_screen.dart';
import 'package:emp_manage_system/features/company/presentation/widgets/company_switcher.dart';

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
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, stack) {
        final error = ErrorHandler().handleError(e, stack);
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: AppTheme.errorColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingLg),
                    Text(
                      'Failed to load dashboard',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    Text(
                      error.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingLg),
                    CustomButton(
                      text: 'Retry',
                      onPressed: () => ref.invalidate(authStateProvider),
                      variant: CustomButtonVariant.primary,
                      icon: Icons.refresh_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      data: (user) => _buildContent(context, user),
    );
  }

  Widget _buildContent(BuildContext context, User? user) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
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
                                color: Colors.white.withValues(alpha: 0.2),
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
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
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
                        const SizedBox(height: AppTheme.spacingXs),
                        Text(
                          'Manage your organization efficiently',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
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
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, 'Quick Stats'),
                  const SizedBox(height: AppTheme.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Employees',
                          value: '128',
                          icon: Icons.people_rounded,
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
                          icon: Icons.event_busy_rounded,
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
                          icon: Icons.task_alt_rounded,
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
                  _buildSectionTitle(context, 'Admin Controls'),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildAdminGrid(context),
                  const SizedBox(height: AppTheme.spacingLg),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context).push(
            PageTransitions.slideUp(const EmployeeImportScreen()),
          );
        },
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Bulk Import'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : AppTheme.textDark,
      ),
    );
  }

  Widget _buildAdminGrid(BuildContext context) {
    final items = [
      _AdminCardData(Icons.people_rounded, 'Employees', AppTheme.infoColor, () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const EmployeeManagementScreen()),
        );
      }),
      _AdminCardData(
          Icons.upload_file_rounded, 'Bulk Import', AppTheme.secondaryColor,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const EmployeeImportScreen()),
        );
      }),
      _AdminCardData(
          Icons.calendar_today_rounded, 'Attendance', AppTheme.accentColor, () {
        Navigator.of(context).pushNamed('/attendance');
      }),
      _AdminCardData(Icons.event_busy_rounded, 'Leaves', AppTheme.primaryDark,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const LeaveScreen()),
        );
      }),
      _AdminCardData(Icons.task_alt_rounded, 'Tasks', AppTheme.primaryColor,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const TaskScreen()),
        );
      }),
      _AdminCardData(Icons.payments_rounded, 'Payroll', AppTheme.successColor,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const PayrollScreen()),
        );
      }),
      _AdminCardData(
          Icons.bar_chart_rounded, 'Reports', AppTheme.errorColor, () {}),
      _AdminCardData(
          Icons.settings_rounded, 'Settings', AppTheme.textSecondary, () {}),
      _AdminCardData(
          Icons.security_rounded, 'Roles', AppTheme.primaryDark, () {}),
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
        onTap: () {
          HapticFeedback.selectionClick();
          item.onTap();
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: item.color.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: item.color.withValues(alpha: 0.06),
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
                  color: item.color.withValues(alpha: 0.1),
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
      _ActivityData(Icons.check_circle_rounded, 'New employee onboarded',
          '2 hours ago', AppTheme.successColor),
      _ActivityData(Icons.edit_rounded, 'Payroll updated for March',
          '5 hours ago', AppTheme.infoColor),
      _ActivityData(Icons.upload_rounded, 'Bulk import: 25 employees added',
          '1 day ago', AppTheme.secondaryColor),
      _ActivityData(Icons.event_busy_rounded, 'Leave approved for John',
          '1 day ago', AppTheme.warningColor),
    ];

    return CustomCard(
      variant: CustomCardVariant.elevated,
      padding: EdgeInsets.zero,
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final index = entry.key;
          final a = entry.value;
          return Column(
            children: [
              if (index > 0)
                Divider(
                  height: 1,
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.1),
                ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXs),
                  decoration: BoxDecoration(
                    color: a.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(a.icon, color: a.color, size: 20),
                ),
                title: Text(a.title, style: const TextStyle(fontSize: 14)),
                subtitle: Text(a.time,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textSecondary),
              ),
            ],
          );
        }).toList(),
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
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () {
              Navigator.of(context).push(
                PageTransitions.slideUp(const EmployeeImportScreen()),
              );
            },
            tooltip: 'Bulk Import',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.people_outline_rounded,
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
                      PageTransitions.slideUp(const EmployeeImportScreen()),
                    );
                  },
                  variant: CustomButtonVariant.primary,
                  icon: Icons.upload_file_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
