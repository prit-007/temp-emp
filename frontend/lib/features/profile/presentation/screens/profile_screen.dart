import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/presentation/screens/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
      body: userState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) {
          final appError = ErrorHandler().handleError(error, stack);
          return ErrorStateWidget(
            message: appError.message,
            onRetry: () => ref.invalidate(authStateProvider),
          );
        },
        data: (user) {
          if (user == null) {
            return const EmptyState(
              icon: Icons.person_off_rounded,
              title: 'No user data',
              message: 'Please try logging in again',
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              children: [
                // Profile header
                CustomCard(
                  variant: CustomCardVariant.elevated,
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  child: Column(
                    children: [
                      AvatarWidget(
                        name: user.name,
                        size: AvatarSize.large,
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      Text(
                        user.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing2xs),
                      Text(
                        user.email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingSm),
                      StatusBadge(
                        label: user.role.toUpperCase(),
                        variant: _roleToVariant(user.role),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms).scale(
                    begin: const Offset(0.95, 0.95),
                    duration: 500.ms,
                    curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingMd),

                // Info card
                CustomCard(
                  variant: CustomCardVariant.outlined,
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        icon: Icons.badge_rounded,
                        label: 'Employee ID',
                        value: user.id,
                      ),
                      const Divider(),
                      _buildInfoRow(
                        icon: Icons.business_rounded,
                        label: 'Department',
                        value: user.departmentId ?? 'Not assigned',
                      ),
                      const Divider(),
                      _buildInfoRow(
                        icon: Icons.supervisor_account_rounded,
                        label: 'Manager',
                        value: user.managerId ?? 'Not assigned',
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(
                    begin: 0.1, duration: 500.ms, curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingMd),

                // Settings card
                CustomCard(
                  variant: CustomCardVariant.elevated,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _buildSettingOption(
                        context,
                        icon: Icons.person_outline_rounded,
                        title: 'Edit Profile',
                        onTap: () {
                          HapticFeedback.selectionClick();
                        },
                      ),
                      const Divider(height: 1),
                      _buildSettingOption(
                        context,
                        icon: Icons.notifications_outlined,
                        title: 'Notifications',
                        onTap: () {
                          HapticFeedback.selectionClick();
                        },
                      ),
                      const Divider(height: 1),
                      _buildSettingOption(
                        context,
                        icon: Icons.security_rounded,
                        title: 'Privacy & Security',
                        onTap: () {
                          HapticFeedback.selectionClick();
                        },
                      ),
                      const Divider(height: 1),
                      _buildSettingOption(
                        context,
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        onTap: () {
                          HapticFeedback.selectionClick();
                        },
                      ),
                      const Divider(height: 1),
                      _buildSettingOption(
                        context,
                        icon: Icons.info_outline_rounded,
                        title: 'About',
                        onTap: () {
                          HapticFeedback.selectionClick();
                        },
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(
                    begin: 0.1, duration: 500.ms, curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingLg),

                // Logout button
                CustomButton(
                  text: 'Logout',
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _confirmLogout(context, ref);
                  },
                  variant: CustomButtonVariant.error,
                  size: CustomButtonSize.large,
                  icon: Icons.logout_rounded,
                  isFullWidth: true,
                ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(
                    begin: 0.1, duration: 500.ms, curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingMd),
              ],
            ),
          );
        },
      ),
    );
  }

  StatusBadgeVariant _roleToVariant(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return StatusBadgeVariant.error;
      case 'manager':
        return StatusBadgeVariant.info;
      default:
        return StatusBadgeVariant.success;
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: AppTheme.spacingMd),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              HapticFeedback.mediumImpact();
              Navigator.of(ctx).pop();
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
