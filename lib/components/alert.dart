import 'package:flutter/material.dart';

enum AlertVariant {
  default_,
  destructive,
  success,
  warning,
  info,
}

class Alert extends StatelessWidget {
  final String? title;
  final String? description;
  final AlertVariant variant;
  final IconData? icon;
  final Widget? child;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry? padding;

  const Alert({
    super.key,
    this.title,
    this.description,
    this.variant = AlertVariant.default_,
    this.icon,
    this.child,
    this.onClose,
    this.padding,
  });

  factory Alert.error({
    String? title,
    String? description,
    VoidCallback? onClose,
  }) {
    return Alert(
      title: title ?? 'Ошибка',
      description: description,
      variant: AlertVariant.destructive,
      icon: Icons.error_outline,
      onClose: onClose,
    );
  }

  factory Alert.success({
    String? title,
    String? description,
    VoidCallback? onClose,
  }) {
    return Alert(
      title: title ?? 'Успешно',
      description: description,
      variant: AlertVariant.success,
      icon: Icons.check_circle_outline,
      onClose: onClose,
    );
  }

  factory Alert.warning({
    String? title,
    String? description,
    VoidCallback? onClose,
  }) {
    return Alert(
      title: title ?? 'Предупреждение',
      description: description,
      variant: AlertVariant.warning,
      icon: Icons.warning_amber_rounded,
      onClose: onClose,
    );
  }

  factory Alert.info({
    String? title,
    String? description,
    VoidCallback? onClose,
  }) {
    return Alert(
      title: title ?? 'Информация',
      description: description,
      variant: AlertVariant.info,
      icon: Icons.info_outline,
      onClose: onClose,
    );
  }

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

  @override
  Widget build(BuildContext context) {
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
          // Icon
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 12),
              child: Icon(
                icon,
                color: _getIconColor(),
                size: 20,
              ),
            ),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      title!,
                      style: TextStyle(
                        color: _getTitleColor(),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (description != null)
                  Text(
                    description!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                if (child != null) child!,
              ],
            ),
          ),

          // Close button
          if (onClose != null)
            GestureDetector(
              onTap: onClose,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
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

// Упрощенный вариант для SnackBar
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