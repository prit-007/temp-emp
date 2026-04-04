import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/dashboard/presentation/screens/dashboard_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(authStateProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
          );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } catch (e, stack) {
      if (!mounted) return;

      final error = ErrorHandler().handleError(e, stack);
      context.showError(error);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo with gradient background
                    Container(
                      width: 120,
                      height: 120,
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingLg),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.business_center_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                    )
                        .animate()
                        .scale(duration: 600.ms, curve: Curves.easeOutBack)
                        .then(delay: 200.ms)
                        .shimmer(
                            duration: 2.seconds,
                            color: Colors.white.withValues(alpha: 0.3)),

                    // App title
                    Text(
                      'EmployeePro',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppTheme.primaryDark,
                      ),
                    ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(
                        begin: 0.3, duration: 500.ms, curve: Curves.easeOut),
                    const SizedBox(height: AppTheme.spacingSm),

                    // Subtitle
                    Text(
                      'Sign in to your account',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(
                        begin: 0.3, duration: 500.ms, curve: Curves.easeOut),
                    const SizedBox(height: AppTheme.spacingXl),

                    // Login card
                    CustomCard(
                      variant: CustomCardVariant.elevated,
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email field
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
                          )
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 400.ms)
                              .slideX(
                                  begin: -0.2,
                                  duration: 400.ms,
                                  curve: Curves.easeOut),
                          const SizedBox(height: AppTheme.spacingMd),

                          // Password field
                          CustomTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Enter your password',
                            prefixIcon: Icons.lock_outlined,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          )
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 500.ms)
                              .slideX(
                                  begin: -0.2,
                                  duration: 400.ms,
                                  curve: Curves.easeOut),
                          const SizedBox(height: AppTheme.spacingSm),

                          // Forgot password link
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Forgot password feature coming soon'),
                                  ),
                                );
                              },
                              child: Text(
                                'Forgot password?',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.primaryDark,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
                          const SizedBox(height: AppTheme.spacingMd),

                          // Sign in button
                          CustomButton(
                            text: 'Sign In',
                            onPressed: _isLoading ? null : _login,
                            variant: CustomButtonVariant.primary,
                            size: CustomButtonSize.large,
                            icon: Icons.login_rounded,
                            isLoading: _isLoading,
                            isFullWidth: true,
                          )
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 700.ms)
                              .slideY(
                                  begin: 0.2,
                                  duration: 400.ms,
                                  curve: Curves.easeOut),
                        ],
                      ),
                    ).animate().fadeIn(duration: 600.ms, delay: 300.ms).scale(
                        begin: const Offset(0.95, 0.95),
                        duration: 600.ms,
                        curve: Curves.easeOut),
                    const SizedBox(height: AppTheme.spacingLg),

                    // Sign up link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sign up feature coming soon'),
                              ),
                            );
                          },
                          child: Text(
                            'Sign Up',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 500.ms, delay: 800.ms).slideY(
                        begin: 0.2, duration: 500.ms, curve: Curves.easeOut),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
