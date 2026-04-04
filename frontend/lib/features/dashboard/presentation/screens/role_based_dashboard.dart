import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(authStateProvider),
                child: const Text('Retry'),
              ),
            ],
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
