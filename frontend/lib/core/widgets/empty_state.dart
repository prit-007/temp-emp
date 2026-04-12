import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'custom_button.dart';

enum EmptyStateType {
  attendance,
  payroll,
  tasks,
  employee,
  team,
  generic,
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? customIllustration;
  final EmptyStateType? type;
  final double? illustrationHeight;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.customIllustration,
    this.type,
    this.illustrationHeight,
  });

  String? get _assetPath {
    switch (type) {
      case EmptyStateType.attendance:
        return 'lib/assets/illustrations/empty_states/attendance.jpg';
      case EmptyStateType.payroll:
        return 'lib/assets/illustrations/empty_states/payroll.jpg';
      case EmptyStateType.tasks:
        return 'lib/assets/illustrations/empty_states/tasks.jpg';
      case EmptyStateType.employee:
        return 'lib/assets/illustrations/empty_states/employee_management.jpg';
      case EmptyStateType.team:
        return 'lib/assets/illustrations/headers/team_time.jpg';
      case EmptyStateType.generic:
      case null:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget illustrationWidget;

    if (customIllustration != null) {
      illustrationWidget = customIllustration!;
    } else if (_assetPath != null) {
      illustrationWidget = Image.asset(
        _assetPath!,
        height: illustrationHeight ?? 150,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildIconFallback(theme),
      );
    } else {
      illustrationWidget = _buildIconFallback(theme);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            illustrationWidget,
            const SizedBox(height: AppTheme.spacingLg),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppTheme.spacingLg),
              CustomButton(
                text: actionLabel!,
                onPressed: onAction,
                variant: CustomButtonVariant.primary,
                icon: Icons.add,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIconFallback(ThemeData theme) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 64,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
      ),
    );
  }
}

// Error state widget
class ErrorStateWidget extends StatelessWidget {
  final String title;
  final String? message;
  final String? errorDetails;
  final VoidCallback? onRetry;
  final bool showDetails;

  const ErrorStateWidget({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.errorDetails,
    this.onRetry,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            // Title
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            // Message
            if (message != null) ...[
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            // Error details (for debugging)
            if (showDetails && errorDetails != null) ...[
              const SizedBox(height: AppTheme.spacingMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: Text(
                  errorDetails!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            ],
            // Retry button
            if (onRetry != null) ...[
              const SizedBox(height: AppTheme.spacingLg),
              CustomButton(
                text: 'Try Again',
                onPressed: onRetry,
                variant: CustomButtonVariant.primary,
                icon: Icons.refresh,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Loading state widget
class LoadingStateWidget extends StatelessWidget {
  final String? message;

  const LoadingStateWidget({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
