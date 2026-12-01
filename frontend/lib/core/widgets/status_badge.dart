import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum StatusBadgeVariant {
  success,
  error,
  warning,
  info,
  neutral,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusBadgeVariant variant;
  final IconData? icon;
  final bool isOutlined;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = StatusBadgeVariant.neutral,
    this.icon,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Variant configuration
    final Color backgroundColor;
    final Color textColor;

    switch (variant) {
      case StatusBadgeVariant.success:
        backgroundColor = isOutlined
            ? Colors.transparent
            : AppTheme.successColor.withOpacity(0.15);
        textColor = AppTheme.successColor;
        break;
      case StatusBadgeVariant.error:
        backgroundColor = isOutlined
            ? Colors.transparent
            : theme.colorScheme.error.withOpacity(0.15);
        textColor = theme.colorScheme.error;
        break;
      case StatusBadgeVariant.warning:
        backgroundColor = isOutlined
            ? Colors.transparent
            : AppTheme.warningColor.withOpacity(0.15);
        textColor = AppTheme.warningColor;
        break;
      case StatusBadgeVariant.info:
        backgroundColor = isOutlined
            ? Colors.transparent
            : AppTheme.infoColor.withOpacity(0.15);
        textColor = AppTheme.infoColor;
        break;
      case StatusBadgeVariant.neutral:
        backgroundColor =
            isOutlined ? Colors.transparent : theme.colorScheme.surfaceVariant;
        textColor = theme.colorScheme.onSurfaceVariant;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSm,
        vertical: AppTheme.spacing2xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: isOutlined
            ? Border.all(
                color: textColor,
                width: 1.5,
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: textColor,
            ),
            const SizedBox(width: AppTheme.spacing2xs),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Dot badge for status indicators
class DotBadge extends StatelessWidget {
  final Color color;
  final double size;

  const DotBadge({
    super.key,
    required this.color,
    this.size = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

// Numeric badge for notifications
class NumericBadge extends StatelessWidget {
  final int count;
  final Color? backgroundColor;
  final Color? textColor;
  final int? maxCount;

  const NumericBadge({
    super.key,
    required this.count,
    this.backgroundColor,
    this.textColor,
    this.maxCount = 99,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayCount = count > maxCount! ? '$maxCount!+' : count.toString();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing2xs,
        vertical: 2,
      ),
      constraints: const BoxConstraints(
        minWidth: 18,
        minHeight: 18,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.error,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Center(
        child: Text(
          displayCount,
          style: theme.textTheme.labelSmall?.copyWith(
            color: textColor ?? Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}
