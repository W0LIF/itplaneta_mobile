import 'package:flutter/material.dart';
import 'dart:ui' show ImageFilter;

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final ModalRoute? currentRoute = ModalRoute.of(context);
    final String routeName = currentRoute?.settings.name ?? '';
    final isDark = true; // TODO: заменить на ThemeProvider

    if (routeName == '/' || routeName == 'onboarding') {
      return const SizedBox.shrink();
    }

    return Container(
      height: 80 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.1),
            width: 0.5,
          ),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
            const Color(0xFF1A1A2E).withOpacity(0.9),
            const Color(0xFF1A1A2E).withOpacity(0.95),
          ]
              : [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.95),
          ],
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  path: '/hub',
                  icon: Icons.home,
                  label: 'Главная',
                  isActive: routeName == '/hub',
                  isDark: isDark,
                  onTap: () => Navigator.pushReplacementNamed(context, '/hub'),
                ),
                _NavItem(
                  path: '/chat',
                  icon: Icons.chat_bubble_outline,
                  label: 'Чат',
                  isActive: routeName == '/chat',
                  isDark: isDark,
                  onTap: () => Navigator.pushReplacementNamed(context, '/chat'),
                ),
                _NavItem(
                  path: '/tasks',
                  icon: Icons.check_box_outlined,
                  label: 'Задачи',
                  isActive: routeName == '/tasks',
                  isDark: isDark,
                  onTap: () => Navigator.pushReplacementNamed(context, '/tasks'),
                ),
                _NavItem(
                  path: '/map',
                  icon: Icons.location_on_outlined,
                  label: 'Карта',
                  isActive: routeName == '/map',
                  isDark: isDark,
                  onTap: () => Navigator.pushReplacementNamed(context, '/map'),
                ),
                _NavItem(
                  path: '/profile',
                  icon: Icons.person_outline,
                  label: 'Профиль',
                  isActive: routeName == '/profile',
                  isDark: isDark,
                  onTap: () => Navigator.pushReplacementNamed(context, '/profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String path;
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.path,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = widget.isDark
        ? const Color(0xFF00F0FF)
        : const Color(0xFF0088DD);
    final Color inactiveColor = widget.isDark
        ? const Color(0xFF8A8A9E)
        : const Color(0xFF5A5A6E);
    final Color activeTextColor = widget.isDark
        ? Colors.white
        : const Color(0xFF0C0C1C);
    final Color gradientStart = widget.isDark
        ? const Color(0xFF00F0FF)
        : const Color(0xFF0088DD);
    final Color gradientEnd = widget.isDark
        ? const Color(0xFFAA00FF)
        : const Color(0xFF8800DD);

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 200),
        tween: Tween(begin: 1.0, end: widget.isActive ? 1.05 : 1.0),
        curve: Curves.easeInOut,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Active indicator line
                      if (widget.isActive)
                        Positioned(
                          top: -12,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 48,
                              height: 4,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [gradientStart, gradientEnd],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),

                      // Icon with glow effect
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Glow animation
                          if (widget.isActive)
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                return Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: gradientStart.withOpacity(
                                      0.1 + _pulseController.value * 0.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: gradientStart.withOpacity(
                                          0.1 + _pulseController.value * 0.2,
                                        ),
                                        blurRadius: 12,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                          // Icon
                          Icon(
                            widget.icon,
                            color: widget.isActive ? activeColor : inactiveColor,
                            size: 24,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.isActive ? activeTextColor : inactiveColor,
                      fontSize: 12,
                      fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}