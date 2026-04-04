import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CustomCardVariant {
  elevated,
  outlined,
  filled,
}

class CustomCard extends StatelessWidget {
  final Widget child;
  final CustomCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? elevation;
  final Color? color;
  final double? borderRadius;
  final Border? border;

  const CustomCard({
    super.key,
    required this.child,
    this.variant = CustomCardVariant.elevated,
    this.padding,
    this.margin,
    this.onTap,
    this.elevation,
    this.color,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Default padding
    final cardPadding = padding ?? const EdgeInsets.all(AppTheme.spacingMd);

    // Variant configuration
    final double cardElevation;
    final Color cardColor;
    final BoxBorder? cardBorder;

    switch (variant) {
      case CustomCardVariant.elevated:
        cardElevation = elevation ?? AppTheme.elevationSm;
        cardColor = color ?? theme.colorScheme.surface;
        cardBorder = border;
        break;

      case CustomCardVariant.outlined:
        cardElevation = 0;
        cardColor = color ?? theme.colorScheme.surface;
        cardBorder = border ??
            Border.all(
              color: isDark
                  ? theme.colorScheme.outline.withOpacity(0.3)
                  : theme.colorScheme.outline.withOpacity(0.2),
              width: 1,
            );
        break;

      case CustomCardVariant.filled:
        cardElevation = 0;
        cardColor = color ??
            (isDark
                ? theme.colorScheme.surfaceVariant
                : theme.colorScheme.surfaceVariant.withOpacity(0.3));
        cardBorder = border;
        break;
    }

    final cardWidget = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLg),
        border: cardBorder,
        boxShadow: cardElevation > 0
            ? [
                BoxShadow(
                  color: theme.colorScheme.shadow.withOpacity(0.1),
                  blurRadius: cardElevation * 2,
                  offset: Offset(0, cardElevation),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: cardPadding,
        child: child,
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius:
              BorderRadius.circular(borderRadius ?? AppTheme.radiusLg),
          child: cardWidget,
        ),
      );
    }

    return cardWidget;
  }
}

// Compact card variant for list items
class CompactCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const CompactCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      variant: CustomCardVariant.filled,
      padding: padding ?? const EdgeInsets.all(AppTheme.spacingSm),
      margin: margin,
      onTap: onTap,
      color: color,
      borderRadius: AppTheme.radiusMd,
      child: child,
    );
  }
}

// Info card with icon and colored accent
class InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomCard(
      variant: CustomCardVariant.outlined,
      onTap: onTap,
      child: Row(
        children: [
          // Icon with colored background
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 24,
            ),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppTheme.spacing2xs),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppTheme.spacingMd),
            trailing!,
          ],
        ],
      ),
    );
  }
}
