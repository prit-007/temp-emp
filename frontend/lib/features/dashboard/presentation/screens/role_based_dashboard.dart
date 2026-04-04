import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/data/models/user.dart';
import 'package:emp_manage_system/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:emp_manage_system/features/manager/presentation/screens/manager_dashboard_screen.dart';
import 'package:emp_manage_system/features/dashboard/presentation/screens/dashboard_screen.dart';

class RoleBasedDashboard extends ConsumerWidget {
  const RoleBasedDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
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
                    'Failed to load user data',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    'Please check your connection and try again',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),
                  CustomButton(
                    text: 'Retry',
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ref.invalidate(authStateProvider);
                    },
                    variant: CustomButtonVariant.primary,
                    icon: Icons.refresh_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Please login to continue')),
          );
        }
        return _buildDashboardForRole(user);
      },
    );
  }

  Widget _buildDashboardForRole(User user) {
    final role = user.role.toLowerCase();

    if (role == 'owner' || role == 'admin') {
      return const AdminDashboardScreen();
    }

    if (role == 'manager' || role == 'project_lead') {
      return const ManagerDashboardScreen();
    }

    return const DashboardScreen();
  }
}
