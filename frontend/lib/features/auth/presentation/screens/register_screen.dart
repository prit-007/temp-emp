import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _selectedRole = 'employee';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();

    try {
      await ref.read(authStateProvider.notifier).register(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            role: _selectedRole,
          );

      if (!mounted) return;

      HapticFeedback.lightImpact();

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: Icon(
              Icons.check_circle_rounded,
              size: 48,
              color: AppTheme.successColor,
            ),
            title: const Text('Registration Successful'),
            content: const Text(
                'Your account has been created. You can now sign in.'),
            actions: [
              CustomButton(
                text: 'Sign In',
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                variant: CustomButtonVariant.primary,
                isFullWidth: true,
              ),
            ],
          ),
        );
      }
    } catch (e, stack) {
      if (!mounted) return;

      HapticFeedback.heavyImpact();

      final error = ErrorHandler().handleError(e, stack);
      context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);
    final isLoading = authState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppTheme.spacingLg * 2,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppTheme.spacingMd),
                        _buildHeader(isDark),
                        const SizedBox(height: AppTheme.spacingXl),
                        _buildRegisterForm(isLoading),
                        const SizedBox(height: AppTheme.spacingLg),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.successGradient,
            borderRadius: BorderRadius.circular(AppTheme.radius2xl),
            boxShadow: [
              BoxShadow(
                color: AppTheme.secondaryColor.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.person_add_rounded,
            size: 40,
            color: Colors.white,
          ),
        ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
        const SizedBox(height: AppTheme.spacingMd),
        Text(
          'Join EmployeePro',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppTheme.textDark,
              ),
        ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(
              begin: 0.2,
              duration: 400.ms,
              curve: Curves.easeOut,
            ),
        const SizedBox(height: AppTheme.spacingXs),
        Text(
          'Create your account to get started',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(
              begin: 0.2,
              duration: 400.ms,
              curve: Curves.easeOut,
            ),
      ],
    );
  }

  Widget _buildRegisterForm(bool isLoading) {
    return CustomCard(
      variant: CustomCardVariant.elevated,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _firstNameController,
                  label: 'First Name',
                  hint: 'John',
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: CustomTextField(
                  controller: _lastNameController,
                  label: 'Last Name',
                  hint: 'Doe',
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingMd),
          CustomTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingMd),
          CustomTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Min. 6 characters',
            prefixIcon: Icons.lock_outlined,
            obscureText: true,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a password';
              }
              if (value.length < 6) {
                return 'Min. 6 characters';
              }
              return null;
            },
          ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingMd),
          CustomTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter password',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingMd),
          _buildRoleDropdown(),
          const SizedBox(height: AppTheme.spacingLg),
          CustomButton(
            text: 'Create Account',
            onPressed: isLoading ? null : _register,
            variant: CustomButtonVariant.primary,
            size: CustomButtonSize.large,
            icon: Icons.person_add_rounded,
            isLoading: isLoading,
            isFullWidth: true,
          ).animate().fadeIn(duration: 400.ms, delay: 400.ms).slideY(
                begin: 0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 200.ms).scale(
          begin: const Offset(0.95, 0.95),
          duration: 500.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildRoleDropdown() {
    final roles = [
      {'value': 'employee', 'label': 'Employee', 'icon': Icons.person},
      {
        'value': 'manager',
        'label': 'Manager',
        'icon': Icons.supervisor_account
      },
      {'value': 'admin', 'label': 'Admin', 'icon': Icons.admin_panel_settings},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Role',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: AppTheme.spacingXs),
        Container(
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedRole,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.badge_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingSm,
              ),
            ),
            items: roles.map((role) {
              return DropdownMenuItem(
                value: role['value'] as String,
                child: Row(
                  children: [
                    Icon(
                      role['icon'] as IconData,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Text(role['label'] as String),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                HapticFeedback.selectionClick();
                setState(() => _selectedRole = value);
              }
            },
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideX(
          begin: -0.2,
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }
}
