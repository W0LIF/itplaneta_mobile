import 'package:flutter/material.dart';

class Accordion extends StatefulWidget {
  final List<AccordionItem> items;
  final bool multiple; // Можно ли открывать несколько одновременно
  final EdgeInsetsGeometry? padding;
  final Decoration? decoration;

  const Accordion({
    super.key,
    required this.items,
    this.multiple = false,
    this.padding,
    this.decoration,
  });

  @override
  State<Accordion> createState() => _AccordionState();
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
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          color: Color(0xFF2A2A3C),
        ),
        itemBuilder: (context, index) {
          final isOpen = _openItems.contains(index);
          return AccordionItemWidget(
            item: widget.items[index],
            isOpen: isOpen,
            onToggle: () {
              setState(() {
                if (widget.multiple) {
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

class AccordionItem {
  final Widget title;
  final Widget content;
  final IconData? icon;
  final Color? iconColor;

  const AccordionItem({
    required this.title,
    required this.content,
    this.icon,
    this.iconColor,
  });
}

class AccordionItemWidget extends StatefulWidget {
  final AccordionItem item;
  final bool isOpen;
  final VoidCallback onToggle;

  const AccordionItemWidget({
    super.key,
    required this.item,
    required this.isOpen,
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
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        children: [
          // Trigger
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onToggle,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    if (widget.item.icon != null) ...[
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: (widget.item.iconColor ?? Colors.cyan)
                              .withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.item.icon,
                          color: widget.item.iconColor ?? const Color(0xFF00F0FF),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: DefaultTextStyle(
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        child: widget.item.title,
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _rotateAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotateAnimation.value * 3.14159,
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF8A8A9E),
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

          // Content
          SizeTransition(
            sizeFactor: _sizeAnimation,
            axis: Axis.vertical,
            child: Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 16,
              ),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Color(0xFFB0B0C0),
                  fontSize: 14,
                ),
                child: widget.item.content,
              ),
            ),
          ),
        ],
      ),
    );
  }
}