import 'package:flutter/material.dart';

// Alert Dialog Root
class AlertDialogRoot extends StatefulWidget {
  final Widget child;
  final bool open;
  final ValueChanged<bool>? onOpenChange;

  const AlertDialogRoot({
    super.key,
    required this.child,
    this.open = false,
    this.onOpenChange,
  });

  @override
  State<AlertDialogRoot> createState() => _AlertDialogRootState();
}

class _AlertDialogRootState extends State<AlertDialogRoot> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _open = widget.open;
  }

  @override
  void didUpdateWidget(covariant AlertDialogRoot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != oldWidget.open) {
      _open = widget.open;
    }
  }

  void setOpen(bool value) {
    setState(() {
      _open = value;
    });
    widget.onOpenChange?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialogInherited(
      open: _open,
      setOpen: setOpen,
      child: widget.child,
    );
  }
}

// Inherited widget for sharing state
class AlertDialogInherited extends InheritedWidget {
  final bool open;
  final void Function(bool) setOpen;

  const AlertDialogInherited({
    super.key,
    required this.open,
    required this.setOpen,
    required super.child,
  });

  static AlertDialogInherited? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AlertDialogInherited>();
  }

  @override
  bool updateShouldNotify(AlertDialogInherited oldWidget) {
    return open != oldWidget.open;
  }
}

// Trigger component
class AlertDialogTrigger extends StatelessWidget {
  final Widget child;

  const AlertDialogTrigger({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);
    if (dialogState == null) {
      throw FlutterError('AlertDialogTrigger must be used within AlertDialogRoot');
    }

    return GestureDetector(
      onTap: () => dialogState.setOpen(true),
      child: child,
    );
  }
}

// Portal component (using Overlay in Flutter)
class AlertDialogPortal extends StatelessWidget {
  final Widget child;

  const AlertDialogPortal({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);
    if (dialogState == null) {
      throw FlutterError('AlertDialogPortal must be used within AlertDialogRoot');
    }

    return dialogState.open
        ? Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) => child,
        ),
      ],
    )
        : const SizedBox.shrink();
  }
}

// Overlay component
class AlertDialogOverlay extends StatelessWidget {
  final VoidCallback? onTap;

  const AlertDialogOverlay({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);
    if (dialogState == null) {
      throw FlutterError('AlertDialogOverlay must be used within AlertDialogRoot');
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: dialogState.open ? 1.0 : 0.0,
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: onTap ?? () => dialogState.setOpen(false),
        child: Container(
          color: Colors.black.withOpacity(0.5),
        ),
      ),
    );
  }
}

// Content component
class AlertDialogContent extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  const AlertDialogContent({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);
    if (dialogState == null) {
      throw FlutterError('AlertDialogContent must be used within AlertDialogRoot');
    }

    return Center(
      child: AnimatedScale(
        scale: dialogState.open ? 1.0 : 0.95,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: dialogState.open ? 1.0 : 0.0,
          curve: Curves.easeInOut,
          child: Container(
            width: maxWidth ?? MediaQuery.of(context).size.width * 0.9,
            constraints: const BoxConstraints(maxWidth: 500),
            padding: padding ?? const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Header component
class AlertDialogHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AlertDialogHeader({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.only(bottom: 16),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        child: child,
      ),
    );
  }
}

// Footer component
class AlertDialogFooter extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final MainAxisAlignment mainAxisAlignment;

  const AlertDialogFooter({
    super.key,
    required this.children,
    this.padding,
    this.mainAxisAlignment = MainAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: mainAxisAlignment,
        children: children.map((child) {
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: child,
          );
        }).toList(),
      ),
    );
  }
}

// Title component
class AlertDialogTitle extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const AlertDialogTitle({
    super.key,
    required this.text,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style ?? const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// Description component
class AlertDialogDescription extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const AlertDialogDescription({
    super.key,
    required this.text,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style ?? const TextStyle(
        color: Color(0xFFB0B0C0),
        fontSize: 14,
        height: 1.5,
      ),
    );
  }
}

// Action button (primary)
class AlertDialogAction extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isDestructive;

  const AlertDialogAction({
    super.key,
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);

    return ElevatedButton(
      onPressed: () {
        dialogState?.setOpen(false);
        onPressed();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isDestructive
            ? const Color(0xFFFF1A6B)
            : const Color(0xFF00F0FF),
        foregroundColor: isDestructive ? Colors.white : const Color(0xFF0C0C1C),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      child: Text(text),
    );
  }
}

// Cancel button (outline)
class AlertDialogCancel extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const AlertDialogCancel({
    super.key,
    required this.text,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final dialogState = AlertDialogInherited.of(context);

    return TextButton(
      onPressed: () {
        dialogState?.setOpen(false);
        onPressed?.call();
      },
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF8A8A9E),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: Text(text),
    );
  }
}

// High-level convenience widget (similar to original but with proper structure)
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
  final bool open;
  final ValueChanged<bool>? onOpenChange;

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
    this.open = false,
    this.onOpenChange,
  });

  factory AlertDialogWidget.confirm({
    required String title,
    required String description,
    required VoidCallback onConfirm,
    String? confirmText,
    String? cancelText,
    bool open = false,
    ValueChanged<bool>? onOpenChange,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.warning,
      actionText: confirmText ?? 'Подтвердить',
      cancelText: cancelText ?? 'Отмена',
      onAction: onConfirm,
      isActionDestructive: true,
      open: open,
      onOpenChange: onOpenChange,
    );
  }

  factory AlertDialogWidget.info({
    required String title,
    required String description,
    VoidCallback? onOk,
    bool open = false,
    ValueChanged<bool>? onOpenChange,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.info,
      actionText: 'OK',
      cancelText: null,
      onAction: onOk,
      open: open,
      onOpenChange: onOpenChange,
    );
  }

  factory AlertDialogWidget.delete({
    required String title,
    required String description,
    required VoidCallback onDelete,
    String? deleteText,
    String? cancelText,
    bool open = false,
    ValueChanged<bool>? onOpenChange,
  }) {
    return AlertDialogWidget(
      title: title,
      description: description,
      variant: AlertDialogVariant.destructive,
      actionText: deleteText ?? 'Удалить',
      cancelText: cancelText ?? 'Отмена',
      onAction: onDelete,
      isActionDestructive: true,
      open: open,
      onOpenChange: onOpenChange,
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
    return AlertDialogRoot(
      open: open,
      onOpenChange: onOpenChange,
      child: Stack(
        children: [
          // Trigger placeholder (must be provided by parent)
          const SizedBox.shrink(),

          // Portal with dialog
          AlertDialogPortal(
            child: Stack(
              children: [
                // Overlay
                AlertDialogOverlay(
                  onTap: () {
                    if (onCancel != null) {
                      onCancel!();
                    }
                  },
                ),

                // Content
                AlertDialogContent(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        AlertDialogHeader(
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: _getAccentColor(),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AlertDialogTitle(text: title!),
                              ),
                            ],
                          ),
                        ),

                      if (description != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: AlertDialogDescription(text: description!),
                        ),

                      if (content != null) content!,

                      AlertDialogFooter(
                        children: [
                          if (cancelText != null)
                            AlertDialogCancel(
                              text: cancelText!,
                              onPressed: onCancel,
                            ),
                          if (actionText != null)
                            AlertDialogAction(
                              text: actionText!,
                              onPressed: onAction ?? () {},
                              isDestructive: isActionDestructive,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Variants enum
enum AlertDialogVariant {
  default_,
  destructive,
  success,
  warning,
  info,
}

// Original utilities (kept for backward compatibility)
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