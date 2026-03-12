import 'package:flutter/material.dart';

// Root Accordion component
class Accordion extends StatefulWidget {
  final List<AccordionItem> items;
  final bool multiple; // Можно ли открывать несколько одновременно
  final EdgeInsetsGeometry? padding;
  final Decoration? decoration;
  final AccordionType type; // single or multiple

  const Accordion({
    super.key,
    required this.items,
    this.multiple = false,
    this.padding,
    this.decoration,
    this.type = AccordionType.single,
  });

  @override
  State<Accordion> createState() => _AccordionState();
}

enum AccordionType {
  single,
  multiple,
}

class _AccordionState extends State<Accordion> {
  final Set<int> _openItems = {};

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.items.length,
        separatorBuilder: (context, index) {
          // Don't show divider after last item
          if (index == widget.items.length - 1) {
            return const SizedBox.shrink();
          }
          return const Divider(
            height: 1,
            color: Color(0xFF2A2A3C),
          );
        },
        itemBuilder: (context, index) {
          final isOpen = _openItems.contains(index);
          return AccordionItemWidget(
            item: widget.items[index],
            isOpen: isOpen,
            index: index,
            onToggle: () {
              setState(() {
                if (widget.multiple || widget.type == AccordionType.multiple) {
                  if (isOpen) {
                    _openItems.remove(index);
                  } else {
                    _openItems.add(index);
                  }
                } else {
                  _openItems.clear();
                  if (!isOpen) {
                    _openItems.add(index);
                  }
                }
              });
            },
          );
        },
      ),
    );
  }
}

// Accordion Item component
class AccordionItem {
  final Widget title;
  final Widget content;
  final IconData? icon;
  final Color? iconColor;
  final bool disabled;
  final String? value; // For controlled mode

  const AccordionItem({
    required this.title,
    required this.content,
    this.icon,
    this.iconColor,
    this.disabled = false,
    this.value,
  });
}

// Accordion Item Widget
class AccordionItemWidget extends StatefulWidget {
  final AccordionItem item;
  final bool isOpen;
  final int index;
  final VoidCallback onToggle;

  const AccordionItemWidget({
    super.key,
    required this.item,
    required this.isOpen,
    required this.index,
    required this.onToggle,
  });

  @override
  State<AccordionItemWidget> createState() => _AccordionItemWidgetState();
}

class _AccordionItemWidgetState extends State<AccordionItemWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotateAnimation;
  late final Animation<double> _sizeAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _sizeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isOpen) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant AccordionItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        border: widget.index == 0 // ИСПРАВЛЕНО: убран widget.item.index
            ? null
            : Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        children: [
          // Trigger with hover and focus states
          MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: Focus(
              onFocusChange: (hasFocus) {
                // Handle focus state if needed
              },
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.item.disabled ? null : widget.onToggle,
                  borderRadius: BorderRadius.circular(8),
                  splashColor: (widget.item.iconColor ?? const Color(0xFF00F0FF))
                      .withOpacity(0.1),
                  highlightColor: Colors.transparent,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: widget.item.disabled
                          ? (isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100)
                          .withOpacity(0.5)
                          : _isHovered
                          ? (widget.item.iconColor ?? const Color(0xFF00F0FF))
                          .withOpacity(0.05)
                          : Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        if (widget.item.icon != null) ...[
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: widget.item.disabled
                                  ? (isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade200)
                                  : (widget.item.iconColor ?? const Color(0xFF00F0FF))
                                  .withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.item.icon,
                              color: widget.item.disabled
                                  ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                                  : widget.item.iconColor ?? const Color(0xFF00F0FF),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: DefaultTextStyle(
                            style: TextStyle(
                              color: widget.item.disabled
                                  ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                                  : (isDark ? Colors.white : const Color(0xFF0C0C1C)),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              decoration: _isHovered && !widget.item.disabled
                                  ? TextDecoration.underline
                                  : null,
                            ),
                            child: widget.item.title,
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _rotateAnimation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _rotateAnimation.value * 3.14159,
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: widget.item.disabled
                                    ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                                    : (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E)),
                                size: 24,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content with animation
          SizeTransition(
            sizeFactor: _sizeAnimation,
            axis: Axis.vertical,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: widget.isOpen ? 1.0 : 0.0,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: 16,
                ),
                child: DefaultTextStyle(
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                    fontSize: 14,
                  ),
                  child: widget.item.content,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Convenience factory for creating accordion items
class AccordionItemFactory {
  static AccordionItem simple({
    required String title,
    required Widget content,
    IconData? icon,
    Color? iconColor,
    bool disabled = false,
  }) {
    return AccordionItem(
      title: Text(title),
      content: content,
      icon: icon,
      iconColor: iconColor,
      disabled: disabled,
    );
  }

  static AccordionItem custom({
    required Widget title,
    required Widget content,
    IconData? icon,
    Color? iconColor,
    bool disabled = false,
  }) {
    return AccordionItem(
      title: title,
      content: content,
      icon: icon,
      iconColor: iconColor,
      disabled: disabled,
    );
  }
}