import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/leave/presentation/screens/leave_screen.dart';
import 'package:emp_manage_system/features/tasks/presentation/screens/task_screen.dart';
import 'package:emp_manage_system/features/company/presentation/widgets/company_switcher.dart';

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
                  gradient: LinearGradient(
                    colors: [AppTheme.secondaryDark, AppTheme.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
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
                                Icons.supervisor_account_rounded,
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
                                    user?.name ?? 'Manager',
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
                          'Manage your team efficiently',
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
                  _buildSectionTitle(context, 'Team Overview'),
                  const SizedBox(height: AppTheme.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Team Members',
                          value: '15',
                          icon: Icons.group_rounded,
                          color: AppTheme.infoColor,
                          trend: '+2',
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
                          value: '3',
                          icon: Icons.event_busy_rounded,
                          color: AppTheme.warningColor,
                          trend: '-1',
                          isPositiveTrend: true,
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
                          value: '8',
                          icon: Icons.task_alt_rounded,
                          color: AppTheme.successColor,
                          trend: '+3',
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
                  _buildSectionTitle(context, 'Team Management'),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildManagerGrid(context),
                  const SizedBox(height: AppTheme.spacingLg),
                  _buildSectionTitle(context, 'Pending Approvals'),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildPendingList(context),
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
    final isDark = theme.brightness == Brightness.dark;
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : AppTheme.textDark,
      ),
    );
  }

  Widget _buildManagerGrid(BuildContext context) {
    final items = [
      _ManagerCardData(Icons.task_alt_rounded, 'Team Tasks', AppTheme.infoColor,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const TaskScreen()),
        );
      }),
      _ManagerCardData(
          Icons.event_busy_rounded, 'Approve Leaves', AppTheme.warningColor,
          () {
        Navigator.of(context).push(
          PageTransitions.slideUp(const LeaveScreen()),
        );
      }),
      _ManagerCardData(Icons.location_on_rounded, 'Team Map',
          AppTheme.secondaryColor, () {}),
      _ManagerCardData(
          Icons.assessment_rounded, 'Reports', AppTheme.primaryDark, () {}),
      _ManagerCardData(
          Icons.group_rounded, 'My Team', AppTheme.primaryColor, () {}),
      _ManagerCardData(
          Icons.notifications_rounded, 'Alerts', AppTheme.errorColor, () {}),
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
          _buildManagerCard(context, items[index], index),
    );
  }

  Widget _buildManagerCard(
      BuildContext context, _ManagerCardData item, int index) {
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

  Widget _buildPendingList(BuildContext context) {
    final pending = [
      _PendingData(
          'John Doe', 'Sick Leave', 'Jan 15-17', AppTheme.warningColor),
      _PendingData('Jane Smith', 'Casual Leave', 'Jan 20', AppTheme.infoColor),
      _PendingData(
          'Bob Wilson', 'Task Review', 'Bug Fix #234', AppTheme.primaryDark),
    ];

    return CustomCard(
      variant: CustomCardVariant.elevated,
      padding: EdgeInsets.zero,
      child: Column(
        children: pending.asMap().entries.map((entry) {
          final index = entry.key;
          final p = entry.value;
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
                    color: p.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(p.icon, color: p.color, size: 20),
                ),
                title: Text(p.name, style: const TextStyle(fontSize: 14)),
                subtitle: Text('${p.type} - ${p.detail}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          color: AppTheme.successColor, size: 22),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined,
                          color: AppTheme.errorColor, size: 22),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                      },
                    ),
                  ],
                ),
              ),
            ],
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
    if (type.contains('Leave')) return Icons.event_busy_rounded;
    return Icons.task_alt_rounded;
  }

  _PendingData(this.name, this.type, this.detail, this.color);
}
