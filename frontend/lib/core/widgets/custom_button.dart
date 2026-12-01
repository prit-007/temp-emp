import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CustomButtonVariant {
  primary,
  secondary,
  outline,
  text,
  error,
  success,
}

enum CustomButtonSize {
  small,
  medium,
  large,
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final CustomButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.size = CustomButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null && !isLoading;

    // Size configuration
    final double height;
    final double horizontalPadding;
    final double verticalPadding;
    final TextStyle textStyle;
    final double iconSize;

    switch (size) {
      case CustomButtonSize.small:
        height = 36;
        horizontalPadding = AppTheme.spacingSm;
        verticalPadding = AppTheme.spacingXs;
        textStyle = theme.textTheme.labelMedium!;
        iconSize = 16;
        break;
      case CustomButtonSize.medium:
        height = 44;
        horizontalPadding = AppTheme.spacingMd;
        verticalPadding = AppTheme.spacingSm;
        textStyle = theme.textTheme.labelLarge!;
        iconSize = 20;
        break;
      case CustomButtonSize.large:
        height = 52;
        horizontalPadding = AppTheme.spacingLg;
        verticalPadding = AppTheme.spacingMd;
        textStyle = theme.textTheme.titleMedium!;
        iconSize = 24;
        break;
    }

    // Variant configuration
    final ButtonStyle buttonStyle;
    final Color textColor;

    switch (variant) {
      case CustomButtonVariant.primary:
        buttonStyle = ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: AppTheme.elevationSm,
          shadowColor: theme.colorScheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = theme.colorScheme.onPrimary;
        break;

      case CustomButtonVariant.secondary:
        buttonStyle = ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: theme.colorScheme.onSecondary,
          elevation: AppTheme.elevationXs,
          shadowColor: theme.colorScheme.secondary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = theme.colorScheme.onSecondary;
        break;

      case CustomButtonVariant.outline:
        buttonStyle = OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          side: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = theme.colorScheme.primary;
        break;

      case CustomButtonVariant.text:
        buttonStyle = TextButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = theme.colorScheme.primary;
        break;

      case CustomButtonVariant.error:
        buttonStyle = ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.error,
          foregroundColor: theme.colorScheme.onError,
          elevation: AppTheme.elevationSm,
          shadowColor: theme.colorScheme.error.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = theme.colorScheme.onError;
        break;

      case CustomButtonVariant.success:
        buttonStyle = ElevatedButton.styleFrom(
          backgroundColor: AppTheme.successColor,
          foregroundColor: Colors.white,
          elevation: AppTheme.elevationSm,
          shadowColor: AppTheme.successColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
        );
        textColor = Colors.white;
        break;
    }

    Widget buildButton() {
      final buttonChild = isLoading
          ? SizedBox(
              width: iconSize,
              height: iconSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(textColor),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: iconSize),
                  SizedBox(width: AppTheme.spacingXs),
                ],
                Text(
                  text,
                  style: textStyle.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );

      switch (variant) {
        case CustomButtonVariant.outline:
          return OutlinedButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: buttonChild,
          );
        case CustomButtonVariant.text:
          return TextButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: buttonChild,
          );
        default:
          return ElevatedButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: buttonChild,
          );
      }
    }

    final button = SizedBox(
      height: height,
      width: isFullWidth ? double.infinity : null,
      child: buildButton(),
    );

    return button;
  }
}

// Icon Button variant
class CustomIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final CustomButtonSize size;
  final String? tooltip;
  final bool isLoading;

  const CustomIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.size = CustomButtonSize.medium,
    this.tooltip,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null && !isLoading;

    // Size configuration
    final double iconSize;
    final double buttonSize;

    switch (size) {
      case CustomButtonSize.small:
        iconSize = 16;
        buttonSize = 36;
        break;
      case CustomButtonSize.medium:
        iconSize = 20;
        buttonSize = 44;
        break;
      case CustomButtonSize.large:
        iconSize = 24;
        buttonSize = 52;
        break;
    }

    // Variant configuration
    final Color backgroundColor;
    final Color foregroundColor;

    switch (variant) {
      case CustomButtonVariant.primary:
        backgroundColor = theme.colorScheme.primary;
        foregroundColor = theme.colorScheme.onPrimary;
        break;
      case CustomButtonVariant.secondary:
        backgroundColor = theme.colorScheme.secondary;
        foregroundColor = theme.colorScheme.onSecondary;
        break;
      case CustomButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = theme.colorScheme.primary;
        break;
      case CustomButtonVariant.text:
        backgroundColor = Colors.transparent;
        foregroundColor = theme.colorScheme.primary;
        break;
      case CustomButtonVariant.error:
        backgroundColor = theme.colorScheme.error;
        foregroundColor = theme.colorScheme.onError;
        break;
      case CustomButtonVariant.success:
        backgroundColor = AppTheme.successColor;
        foregroundColor = Colors.white;
        break;
    }

    final button = SizedBox(
      width: buttonSize,
      height: buttonSize,
      child: IconButton(
        onPressed: isEnabled ? onPressed : null,
        icon: isLoading
            ? SizedBox(
                width: iconSize,
                height: iconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Icon(icon, size: iconSize),
        style: IconButton.styleFrom(
          backgroundColor: variant == CustomButtonVariant.outline ||
                  variant == CustomButtonVariant.text
              ? Colors.transparent
              : backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            side: variant == CustomButtonVariant.outline
                ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
                : BorderSide.none,
          ),
        ),
        tooltip: tooltip,
      ),
    );

    return button;
  }
}
