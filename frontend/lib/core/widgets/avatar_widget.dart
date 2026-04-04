import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AvatarSize {
  small,
  medium,
  large,
  extraLarge,
}

class AvatarWidget extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final AvatarSize size;
  final Color? backgroundColor;
  final Color? textColor;
  final VoidCallback? onTap;
  final bool showBorder;
  final Widget? badge;

  const AvatarWidget({
    super.key,
    this.imageUrl,
    this.name,
    this.size = AvatarSize.medium,
    this.backgroundColor,
    this.textColor,
    this.onTap,
    this.showBorder = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Size configuration
    final double avatarSize;
    final double fontSize;

    switch (size) {
      case AvatarSize.small:
        avatarSize = 32;
        fontSize = 14;
        break;
      case AvatarSize.medium:
        avatarSize = 48;
        fontSize = 18;
        break;
      case AvatarSize.large:
        avatarSize = 64;
        fontSize = 24;
        break;
      case AvatarSize.extraLarge:
        avatarSize = 96;
        fontSize = 36;
        break;
    }

    // Generate initials from name
    String getInitials() {
      if (name == null || name!.isEmpty) return '?';
      final words = name!.trim().split(' ');
      if (words.length == 1) {
        return words[0].substring(0, 1).toUpperCase();
      }
      return '${words[0].substring(0, 1)}${words[1].substring(0, 1)}'
          .toUpperCase();
    }

    // Generate color from name for consistency
    Color generateColor() {
      if (backgroundColor != null) return backgroundColor!;
      if (name == null || name!.isEmpty) {
        return theme.colorScheme.surfaceVariant;
      }

      final colors = [
        AppTheme.primaryColor,
        AppTheme.secondaryColor,
        AppTheme.accentColor,
        AppTheme.infoColor,
        const Color(0xFF8B5CF6), // Purple
        const Color(0xFFEC4899), // Pink
        const Color(0xFF14B8A6), // Teal
      ];

      final hash = name!.hashCode.abs();
      return colors[hash % colors.length];
    }

    final avatarWidget = Stack(
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: showBorder
                ? Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                    width: 2,
                  )
                : null,
            boxShadow: showBorder
                ? [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: CircleAvatar(
            radius: avatarSize / 2,
            backgroundColor: generateColor(),
            backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
                ? NetworkImage(imageUrl!)
                : null,
            child: imageUrl == null || imageUrl!.isEmpty
                ? Text(
                    getInitials(),
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: textColor ?? Colors.white,
                    ),
                  )
                : null,
          ),
        ),
        if (badge != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: badge!,
          ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatarWidget,
      );
    }

    return avatarWidget;
  }
}

// Online status badge for avatars
class OnlineStatusBadge extends StatelessWidget {
  final bool isOnline;
  final double size;

  const OnlineStatusBadge({
    super.key,
    required this.isOnline,
    this.size = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isOnline ? AppTheme.successColor : AppTheme.textSecondary,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
      ),
    );
  }
}

// Avatar group for showing multiple users
class AvatarGroup extends StatelessWidget {
  final List<String> names;
  final List<String?> imageUrls;
  final int maxVisible;
  final AvatarSize size;
  final VoidCallback? onTap;

  const AvatarGroup({
    super.key,
    required this.names,
    this.imageUrls = const [],
    this.maxVisible = 3,
    this.size = AvatarSize.small,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleCount = names.length > maxVisible ? maxVisible : names.length;
    final remainingCount = names.length - maxVisible;

    // Size configuration
    final double avatarSize;
    switch (size) {
      case AvatarSize.small:
        avatarSize = 32;
        break;
      case AvatarSize.medium:
        avatarSize = 48;
        break;
      case AvatarSize.large:
        avatarSize = 64;
        break;
      case AvatarSize.extraLarge:
        avatarSize = 96;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: avatarSize,
        width: (avatarSize * 0.7 * visibleCount) +
            (remainingCount > 0 ? avatarSize * 0.7 : 0),
        child: Stack(
          children: [
            // Visible avatars
            ...List.generate(visibleCount, (index) {
              return Positioned(
                left: index * avatarSize * 0.7,
                child: AvatarWidget(
                  name: names[index],
                  imageUrl: imageUrls.length > index ? imageUrls[index] : null,
                  size: size,
                  showBorder: true,
                ),
              );
            }),
            // Remaining count indicator
            if (remainingCount > 0)
              Positioned(
                left: visibleCount * avatarSize * 0.7,
                child: Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.surfaceVariant,
                    border: Border.all(
                      color: theme.colorScheme.outline.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '+$remainingCount',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
