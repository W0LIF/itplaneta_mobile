import 'package:flutter/material.dart';

enum NeoButtonVariant { primary, secondary, outline }
enum NeoButtonSize { sm, md, lg }

class NeoButton extends StatefulWidget {
  final Widget child;
  final NeoButtonVariant variant;
  final NeoButtonSize size;
  final VoidCallback? onPressed;
  final double? width;
  final bool isLarge; // Добавлено для совместимости с Demo

  const NeoButton({
    super.key,
    required this.child,
    this.variant = NeoButtonVariant.primary,
    this.size = NeoButtonSize.md,
    this.onPressed,
    this.width,
    this.isLarge = false, // По умолчанию false
  });

  // Конструктор для удобства использования с текстом (как в React версии)
  factory NeoButton.text({
    required String text,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isLarge = false,
  }) {
    return NeoButton(
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      variant: isPrimary ? NeoButtonVariant.primary : NeoButtonVariant.outline,
      size: isLarge ? NeoButtonSize.lg : NeoButtonSize.md,
      onPressed: onPressed,
      isLarge: isLarge,
    );
  }

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = true);
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = false);
    _animationController.reverse();
    widget.onPressed!();
  }

  void _handleTapCancel() {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: widget.isLarge ? double.infinity : widget.width,
              transform: Matrix4.identity()
                ..scale(1 - (_animationController.value * 0.05))
                ..translate(
                  0.0,
                  _isPressed ? 2.0 : 0.0,
                ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: _getGradient(),
                  border: _getBorder(),
                  boxShadow: _getShadow(),
                ),
                child: Container(
                  height: _getHeight(),
                  padding: EdgeInsets.symmetric(
                    horizontal: _getHorizontalPadding(),
                  ),
                  child: Center(
                    child: DefaultTextStyle(
                      style: _getTextStyle(),
                      child: widget.child,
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

  double _getHeight() {
    if (widget.isLarge) return 64;

    switch (widget.size) {
      case NeoButtonSize.sm:
        return 44;
      case NeoButtonSize.md:
        return 56;
      case NeoButtonSize.lg:
        return 64;
    }
  }

  double _getHorizontalPadding() {
    if (widget.isLarge) return 24;

    switch (widget.size) {
      case NeoButtonSize.sm:
        return 24;
      case NeoButtonSize.md:
        return 32;
      case NeoButtonSize.lg:
        return 40;
    }
  }

  Gradient? _getGradient() {
    if (widget.onPressed == null) return null;

    switch (widget.variant) {
      case NeoButtonVariant.primary:
        return LinearGradient(
          colors: [
            _isHovered
                ? const Color(0xFF40F0FF)
                : const Color(0xFF00F0FF),
            _isHovered
                ? const Color(0xFFBB40FF)
                : const Color(0xFFAA00FF),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case NeoButtonVariant.secondary:
        return LinearGradient(
          colors: [
            _isHovered
                ? const Color(0xFFBB40FF)
                : const Color(0xFFAA00FF),
            _isHovered
                ? const Color(0xFFBB40FF)
                : const Color(0xFFAA00FF),
          ],
        );
      case NeoButtonVariant.outline:
        return null;
    }
  }

  Border? _getBorder() {
    if (widget.variant == NeoButtonVariant.outline) {
      return Border.all(
        color: _isHovered
            ? const Color(0xFF00F0FF)
            : Colors.white,
        width: _isHovered ? 2.5 : 2,
      );
    }
    return null;
  }

  List<BoxShadow>? _getShadow() {
    if (widget.onPressed == null) return null;

    final opacity = _isHovered ? 0.5 : 0.3;
    final blurRadius = _isHovered ? 40.0 : 30.0;

    switch (widget.variant) {
      case NeoButtonVariant.primary:
        return [
          BoxShadow(
            color: const Color(0xFF00F0FF).withOpacity(opacity),
            blurRadius: blurRadius,
            spreadRadius: _isPressed ? 5 : 0,
          ),
          if (_isHovered)
            BoxShadow(
              color: const Color(0xFFAA00FF).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 0,
            ),
        ];
      case NeoButtonVariant.secondary:
        return [
          BoxShadow(
            color: const Color(0xFFAA00FF).withOpacity(opacity),
            blurRadius: blurRadius,
            spreadRadius: _isPressed ? 5 : 0,
          ),
        ];
      case NeoButtonVariant.outline:
        return null;
    }
  }

  TextStyle _getTextStyle() {
    final color = widget.onPressed == null
        ? Colors.grey
        : widget.variant == NeoButtonVariant.outline
        ? (_isHovered ? const Color(0xFF00F0FF) : Colors.white)
        : const Color(0xFF0C0C1C);

    final baseStyle = TextStyle(
      color: color,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
    );

    if (widget.isLarge) {
      return baseStyle.copyWith(fontSize: 18);
    }

    switch (widget.size) {
      case NeoButtonSize.sm:
        return baseStyle.copyWith(fontSize: 14);
      case NeoButtonSize.md:
        return baseStyle.copyWith(fontSize: 16);
      case NeoButtonSize.lg:
        return baseStyle.copyWith(fontSize: 18);
    }
  }
}