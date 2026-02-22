import 'package:flutter/material.dart';

enum NeoButtonVariant { primary, secondary, outline }
enum NeoButtonSize { sm, md, lg }

class NeoButton extends StatelessWidget {
  final Widget child;
  final NeoButtonVariant variant;
  final NeoButtonSize size;
  final VoidCallback? onPressed;
  final double? width;

  const NeoButton({
    super.key,
    required this.child,
    this.variant = NeoButtonVariant.primary,
    this.size = NeoButtonSize.md,
    this.onPressed,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(40),
          splashColor: Colors.white.withOpacity(0.2),
          highlightColor: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: _getGradient(),
              border: _getBorder(),
              boxShadow: _getShadow(),
            ),
            child: Container(
              height: _getHeight(),
              padding: EdgeInsets.symmetric(horizontal: _getHorizontalPadding()),
              child: Center(
                child: DefaultTextStyle(
                  style: _getTextStyle(),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _getHeight() {
    switch (size) {
      case NeoButtonSize.sm:
        return 44;
      case NeoButtonSize.md:
        return 56;
      case NeoButtonSize.lg:
        return 64;
    }
  }

  double _getHorizontalPadding() {
    switch (size) {
      case NeoButtonSize.sm:
        return 24;
      case NeoButtonSize.md:
        return 32;
      case NeoButtonSize.lg:
        return 40;
    }
  }

  Gradient? _getGradient() {
    switch (variant) {
      case NeoButtonVariant.primary:
        return const LinearGradient(
          colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case NeoButtonVariant.secondary:
        return LinearGradient(
          colors: [const Color(0xFFAA00FF), const Color(0xFFAA00FF)],
        );
      case NeoButtonVariant.outline:
        return null;
    }
  }

  Border? _getBorder() {
    if (variant == NeoButtonVariant.outline) {
      return Border.all(
        color: Colors.white,
        width: 2,
      );
    }
    return null;
  }

  List<BoxShadow>? _getShadow() {
    if (onPressed == null) return null;

    switch (variant) {
      case NeoButtonVariant.primary:
        return [
          BoxShadow(
            color: const Color(0xFF00F0FF).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 0,
          ),
        ];
      case NeoButtonVariant.secondary:
        return [
          BoxShadow(
            color: const Color(0xFFAA00FF).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 0,
          ),
        ];
      case NeoButtonVariant.outline:
        return null;
    }
  }

  TextStyle _getTextStyle() {
    final baseStyle = TextStyle(
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    );

    switch (size) {
      case NeoButtonSize.sm:
        return baseStyle.copyWith(fontSize: 14);
      case NeoButtonSize.md:
        return baseStyle.copyWith(fontSize: 16);
      case NeoButtonSize.lg:
        return baseStyle.copyWith(fontSize: 18);
    }
  }
}