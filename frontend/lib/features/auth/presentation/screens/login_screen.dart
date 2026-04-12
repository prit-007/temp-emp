import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/auth/presentation/screens/register_screen.dart';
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
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final storage = ref.read(storageProvider);
    final rememberedEmail = await storage.read(key: 'remembered_email');
    if (rememberedEmail != null && mounted) {
      setState(() {
        _rememberMe = true;
        _emailController.text = rememberedEmail;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();

    if (_rememberMe) {
      final storage = ref.read(storageProvider);
      await storage.write(
          key: 'remembered_email', value: _emailController.text.trim());
    } else {
      final storage = ref.read(storageProvider);
      await storage.delete(key: 'remembered_email');
    }

    try {
      await ref.read(authStateProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
          );

      if (!mounted) return;

      HapticFeedback.lightImpact();

      Navigator.of(context).pushReplacement(
        PageTransitions.fadeScale(const DashboardScreen()),
      );
    } catch (e, stack) {
      if (!mounted) return;

      HapticFeedback.heavyImpact();

      final error = ErrorHandler().handleError(e, stack);
      context.showError(error);
    }
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => _ForgotPasswordDialog(),
    );
  }

  void _navigateToRegister() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(PageTransitions.slideUp(const RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);

    return Scaffold(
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
                        const SizedBox(height: AppTheme.spacingXl),
                        _buildHeader(isDark),
                        const SizedBox(height: AppTheme.spacing2xl),
                        _buildLoginForm(authState),
                        const Spacer(),
                        _buildFooter(theme),
                        const SizedBox(height: AppTheme.spacingMd),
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
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radius2xl),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.business_center_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            Positioned(
              bottom: -10,
              right: -10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'lib/assets/illustrations/auth/Mobile-login-Cristina.jpg',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ],
        )
            .animate()
            .scale(duration: 600.ms, curve: Curves.easeOutBack)
            .then(delay: 200.ms)
            .shimmer(
              duration: 2.seconds,
              color: Colors.white.withValues(alpha: 0.2),
            ),
        const SizedBox(height: AppTheme.spacingLg),
        Text(
          'Welcome back',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppTheme.textDark,
              ),
        ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(
              begin: 0.3,
              duration: 500.ms,
              curve: Curves.easeOut,
            ),
        const SizedBox(height: AppTheme.spacingXs),
        Text(
          'Sign in to continue to EmployeePro',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(
              begin: 0.3,
              duration: 500.ms,
              curve: Curves.easeOut,
            ),
      ],
    );
  }

  Widget _buildLoginForm(AsyncValue<dynamic> authState) {
    final isLoading = authState is AsyncLoading;

    return CustomCard(
      variant: CustomCardVariant.elevated,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          ).animate().fadeIn(duration: 400.ms, delay: 400.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingMd),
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
          ).animate().fadeIn(duration: 400.ms, delay: 500.ms).slideX(
                begin: -0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
          const SizedBox(height: AppTheme.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        setState(() => _rememberMe = value ?? false);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusXs),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingXs),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _rememberMe = !_rememberMe);
                    },
                    child: Text(
                      'Remember me',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _showForgotPasswordDialog,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingSm,
                    vertical: AppTheme.spacingXs,
                  ),
                ),
                child: Text(
                  'Forgot password?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
          const SizedBox(height: AppTheme.spacingMd),
          CustomButton(
            text: 'Sign In',
            onPressed: isLoading ? null : _login,
            variant: CustomButtonVariant.primary,
            size: CustomButtonSize.large,
            icon: Icons.login_rounded,
            isLoading: isLoading,
            isFullWidth: true,
          ).animate().fadeIn(duration: 400.ms, delay: 700.ms).slideY(
                begin: 0.2,
                duration: 400.ms,
                curve: Curves.easeOut,
              ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms).scale(
          begin: const Offset(0.95, 0.95),
          duration: 600.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildFooter(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: _navigateToRegister,
          child: Text(
            'Sign Up',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms, delay: 800.ms).slideY(
          begin: 0.2,
          duration: 500.ms,
          curve: Curves.easeOut,
        );
  }
}

class _ForgotPasswordDialog extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<_ForgotPasswordDialog> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.post('/password/reset/request', data: {
        'email': _emailController.text.trim(),
      });

      if (!mounted) return;

      HapticFeedback.lightImpact();

      Navigator.of(context).pop();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(
            Icons.mark_email_read_rounded,
            size: 48,
            color: AppTheme.successColor,
          ),
          title: const Text('Check your email'),
          content: Text(
            'If an account exists with ${_emailController.text.trim()}, you will receive a password reset link.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e, stack) {
      if (!mounted) return;

      HapticFeedback.heavyImpact();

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
    return AlertDialog(
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'lib/assets/illustrations/auth/forgot_password.jpg',
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(width: 12),
          const Text('Reset Password'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter your email address and we\'ll send you a link to reset your password.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            CustomTextField(
              controller: _emailController,
              hint: 'you@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        CustomButton(
          text: 'Send Link',
          onPressed: _isLoading ? null : _submit,
          variant: CustomButtonVariant.primary,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}
