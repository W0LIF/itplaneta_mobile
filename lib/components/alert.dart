import 'package:flutter/material.dart';

// Alert variants using enum (similar to cva in React)
enum AlertVariant {
  default_,
  destructive,
  success,
  warning,
  info,
}

// Alert component with role="alert" for accessibility
class Alert extends StatelessWidget {
  final String? title;
  final String? description;
  final AlertVariant variant;
  final IconData? icon;
  final Widget? child;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry? padding;
  final bool hasIcon; // Controls grid layout
  final Widget? customIcon; // For custom icon widget

  const Alert({
    super.key,
    this.title,
    this.description,
    this.variant = AlertVariant.default_,
    this.icon,
    this.child,
    this.onClose,
    this.padding,
    this.hasIcon = false,
    this.customIcon,
  });

  // Factory constructors for different variants
  factory Alert.error({
    String? title,
    String? description,
    VoidCallback? onClose,
    Widget? child,
  }) {
    return Alert(
      title: title ?? 'Ошибка',
      description: description,
      variant: AlertVariant.destructive,
      icon: Icons.error_outline,
      onClose: onClose,
      child: child,
      hasIcon: true,
    );
  }

  factory Alert.success({
    String? title,
    String? description,
    VoidCallback? onClose,
    Widget? child,
  }) {
    return Alert(
      title: title ?? 'Успешно',
      description: description,
      variant: AlertVariant.success,
      icon: Icons.check_circle_outline,
      onClose: onClose,
      child: child,
      hasIcon: true,
    );
  }

  factory Alert.warning({
    String? title,
    String? description,
    VoidCallback? onClose,
    Widget? child,
  }) {
    return Alert(
      title: title ?? 'Предупреждение',
      description: description,
      variant: AlertVariant.warning,
      icon: Icons.warning_amber_rounded,
      onClose: onClose,
      child: child,
      hasIcon: true,
    );
  }

  factory Alert.info({
    String? title,
    String? description,
    VoidCallback? onClose,
    Widget? child,
  }) {
    return Alert(
      title: title ?? 'Информация',
      description: description,
      variant: AlertVariant.info,
      icon: Icons.info_outline,
      onClose: onClose,
      child: child,
      hasIcon: true,
    );
  }

  // Color getters based on variant
  Color _getBackgroundColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B).withOpacity(0.1);
      case AlertVariant.success:
        return const Color(0xFF00E676).withOpacity(0.1);
      case AlertVariant.warning:
        return const Color(0xFFFFB800).withOpacity(0.1);
      case AlertVariant.info:
        return const Color(0xFF00F0FF).withOpacity(0.1);
      default:
        return const Color(0xFF1A1A2E);
    }
  }

  Color _getBorderColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B).withOpacity(0.3);
      case AlertVariant.success:
        return const Color(0xFF00E676).withOpacity(0.3);
      case AlertVariant.warning:
        return const Color(0xFFFFB800).withOpacity(0.3);
      case AlertVariant.info:
        return const Color(0xFF00F0FF).withOpacity(0.3);
      default:
        return Colors.white.withOpacity(0.1);
    }
  }

  Color _getIconColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B);
      case AlertVariant.success:
        return const Color(0xFF00E676);
      case AlertVariant.warning:
        return const Color(0xFFFFB800);
      case AlertVariant.info:
        return const Color(0xFF00F0FF);
      default:
        return Colors.white;
    }
  }

  Color _getTitleColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B);
      case AlertVariant.success:
        return const Color(0xFF00E676);
      case AlertVariant.warning:
        return const Color(0xFFFFB800);
      case AlertVariant.info:
        return const Color(0xFF00F0FF);
      default:
        return Colors.white;
    }
  }

  Color _getDescriptionColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B).withOpacity(0.9);
      default:
        return Colors.white.withOpacity(0.9);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasIconWidget = icon != null || customIcon != null;

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon column (if has icon)
          if (hasIconWidget)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 12),
              child: customIcon ??
                  Icon(
                    icon,
                    color: _getIconColor(),
                    size: 20,
                  ),
            ),

          // Content column (takes remaining space)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                if (title != null)
                  AlertTitle(
                    title: title!,
                    color: _getTitleColor(),
                  ),

                // Description
                if (description != null)
                  AlertDescription(
                    description: description!,
                    color: _getDescriptionColor(),
                  ),

                // Custom child content
                if (child != null) child!,
              ],
            ),
          ),

          // Close button column
          if (onClose != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: onClose,
                child: Icon(
                  Icons.close,
                  color: Colors.white.withOpacity(0.5),
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// AlertTitle component
class AlertTitle extends StatelessWidget {
  final String title;
  final Color? color;
  final TextStyle? style;
  final int? maxLines;

  const AlertTitle({
    super.key,
    required this.title,
    this.color,
    this.style,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
        style: style ??
            TextStyle(
              color: color ?? Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.25, // tracking-tight in React
            ),
      ),
    );
  }
}

// AlertDescription component
class AlertDescription extends StatelessWidget {
  final String description;
  final Color? color;
  final TextStyle? style;
  final List<InlineSpan>? children;

  const AlertDescription({
    super.key,
    required this.description,
    this.color,
    this.style,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: children != null
          ? RichText(
        text: TextSpan(
          style: style ??
              TextStyle(
                color: color ?? Colors.white.withOpacity(0.9),
                fontSize: 13,
                height: 1.5, // leading-relaxed
              ),
          children: children!,
        ),
      )
          : Text(
        description,
        style: style ??
            TextStyle(
              color: color ?? Colors.white.withOpacity(0.9),
              fontSize: 13,
              height: 1.5, // leading-relaxed
            ),
      ),
    );
  }
}

// Alert with grid layout (alternative implementation closer to React version)
class GridAlert extends StatelessWidget {
  final String? title;
  final String? description;
  final AlertVariant variant;
  final Widget? icon;
  final Widget? child;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry? padding;

  const GridAlert({
    super.key,
    this.title,
    this.description,
    this.variant = AlertVariant.default_,
    this.icon,
    this.child,
    this.onClose,
    this.padding,
  });

  Color _getBackgroundColor() {
    switch (variant) {
      case AlertVariant.destructive:
        return const Color(0xFFFF1A6B);
      case AlertVariant.success:
        return const Color(0xFF00E676);
      case AlertVariant.warning:
        return const Color(0xFFFFB800);
      case AlertVariant.info:
        return const Color(0xFF00F0FF);
      default:
        return const Color(0xFF1A1A2E);
    }
  }

  Color _getTextColor() {
    switch (variant) {
      case AlertVariant.destructive:
      case AlertVariant.success:
      case AlertVariant.warning:
      case AlertVariant.info:
        return Colors.white;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getBackgroundColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBackgroundColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 12),
              child: IconTheme(
                data: IconThemeData(
                  color: _getBackgroundColor(),
                  size: 20,
                ),
                child: icon!,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: TextStyle(
                      color: _getBackgroundColor(),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (description != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      description!,
                      style: TextStyle(
                        color: _getBackgroundColor().withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ),
                if (child != null) child!,
              ],
            ),
          ),
          if (onClose != null)
            GestureDetector(
              onTap: onClose,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.close,
                  color: _getBackgroundColor().withOpacity(0.7),
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Utils for SnackBar alerts (kept from original)
class AlertUtils {
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFFF1A6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF00E676),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static void showWarning(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFFFB800),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF00F0FF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}