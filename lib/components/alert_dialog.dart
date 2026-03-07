import 'package:flutter/material.dart';

enum AlertDialogVariant {
  default_,
  destructive,
  success,
  warning,
  info,
}

class AlertDialogWidget extends StatelessWidget {
  final String? title;
  final String? description;
  final Widget? content;
  final AlertDialogVariant variant;
  final String? cancelText;
  final String? actionText;
  final VoidCallback? onCancel;
  final VoidCallback? onAction;
  final bool isActionDestructive;

  const AlertDialogWidget({
    super.key,
    this.title,
    this.description,
    this.content,
    this.variant = AlertDialogVariant.default_,
    this.cancelText = 'Отмена',
    this.actionText = 'Подтвердить',
    this.onCancel,
    this.onAction,
    this.isActionDestructive = false,
  });

  factory AlertDialogWidget.confirm({
    required String title,
    required String description,
    required VoidCallback onConfirm,
    String? confirmText,
    String? cancelText,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.warning,
      actionText: confirmText ?? 'Подтвердить',
      cancelText: cancelText ?? 'Отмена',
      onAction: onConfirm,
      isActionDestructive: true,
    );
  }

  factory AlertDialogWidget.info({
    required String title,
    required String description,
    VoidCallback? onOk,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.info,
      actionText: 'OK',
      cancelText: null,
      onAction: onOk,
    );
  }

  factory AlertDialogWidget.delete({
    required String title,
    required String description,
    required VoidCallback onDelete,
    String? deleteText,
    String? cancelText,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.destructive,
      actionText: deleteText ?? 'Удалить',
      cancelText: cancelText ?? 'Отмена',
      onAction: onDelete,
      isActionDestructive: true,
    );
  }

  Color _getAccentColor() {
    switch (variant) {
      case AlertDialogVariant.destructive:
        return const Color(0xFFFF1A6B);
      case AlertDialogVariant.success:
        return const Color(0xFF00E676);
      case AlertDialogVariant.warning:
        return const Color(0xFFFFB800);
      case AlertDialogVariant.info:
        return const Color(0xFF00F0FF);
      default:
        return const Color(0xFF00F0FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Заголовок
            if (title != null)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _getAccentColor(),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Контент
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (description != null)
                    Text(
                      description!,
                      style: const TextStyle(
                        color: Color(0xFFB0B0C0),
                        fontSize: 16,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (content != null) content!,
                ],
              ),
            ),

            // Действия
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (cancelText != null)
                    Expanded(
                      child: TextButton(
                        onPressed: onCancel ?? () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF8A8A9E),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(cancelText!),
                      ),
                    ),
                  if (cancelText != null && actionText != null)
                    const SizedBox(width: 12),
                  if (actionText != null)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onAction?.call();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isActionDestructive
                              ? const Color(0xFFFF1A6B)
                              : _getAccentColor(),
                          foregroundColor: isActionDestructive
                              ? Colors.white
                              : const Color(0xFF0C0C1C),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(actionText!),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Утилиты для показа диалогов
class AlertDialogUtils {
  static Future<void> showConfirm({
    required BuildContext context,
    required String title,
    required String description,
    required VoidCallback onConfirm,
    String? confirmText,
    String? cancelText,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialogWidget.confirm(
        title: title,
        description: description,
        onConfirm: onConfirm,
        confirmText: confirmText,
        cancelText: cancelText,
      ),
    );
  }

  static Future<void> showDelete({
    required BuildContext context,
    required String title,
    required String description,
    required VoidCallback onDelete,
    String? deleteText,
    String? cancelText,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialogWidget.delete(
        title: title,
        description: description,
        onDelete: onDelete,
        deleteText: deleteText,
        cancelText: cancelText,
      ),
    );
  }

  static Future<void> showInfo({
    required BuildContext context,
    required String title,
    required String description,
    VoidCallback? onOk,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialogWidget.info(
        title: title,
        description: description,
        onOk: onOk,
      ),
    );
  }
}