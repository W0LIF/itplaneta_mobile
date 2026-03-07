import 'package:flutter/material.dart';
import 'dart:ui' show ImageFilter;

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    // Get current route
    final ModalRoute? currentRoute = ModalRoute.of(context);
    final String routeName = currentRoute?.settings.name ?? '';

    // Don't show on onboarding (root path)
    if (routeName == '/' || routeName == 'onboarding') {
      return const SizedBox.shrink();
    }

    return Container(
      height: 80 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 0.5,
          ),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1A1A2E).withOpacity(0.9),
            const Color(0xFF1A1A2E).withOpacity(0.95),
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
                  routeName: 'hub',
                  icon: Icons.home,
                  label: 'Главная',
                  isActive: routeName == 'hub',
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/hub');
                  },
                ),
                _NavItem(
                  path: '/chat',
                  routeName: 'chat',
                  icon: Icons.chat_bubble_outline,
                  label: 'Чат',
                  isActive: routeName == 'chat',
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/chat');
                  },
                ),
                _NavItem(
                  path: '/tasks',
                  routeName: 'tasks',
                  icon: Icons.check_box_outlined,
                  label: 'Задачи',
                  isActive: routeName == 'tasks',
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/tasks');
                  },
                ),
                _NavItem(
                  path: '/map',
                  routeName: 'map',
                  icon: Icons.location_on_outlined,
                  label: 'Карта',
                  isActive: routeName == 'map',
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/map');
                  },
                ),
                _NavItem(
                  path: '/profile',
                  routeName: 'profile',
                  icon: Icons.person_outline,
                  label: 'Профиль',
                  isActive: routeName == 'profile',
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/profile');
                  },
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
  final String routeName;
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.path,
    required this.routeName,
    required this.icon,
    required this.label,
    required this.isActive,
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
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 200),
        tween: Tween(begin: 1.0, end: widget.isActive ? 1.1 : 1.0),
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
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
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
                                    color: const Color(0xFF00F0FF).withOpacity(
                                      0.1 + _pulseController.value * 0.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF00F0FF).withOpacity(
                                          0.1 + _pulseController.value * 0.2,
                                        ),
                                        blurRadius: 8,
                                        spreadRadius: 0,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                          // Icon
                          Icon(
                            widget.icon,
                            color: widget.isActive
                                ? const Color(0xFF00F0FF)
                                : const Color(0xFF8A8A9E),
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
                      color: widget.isActive
                          ? Colors.white
                          : const Color(0xFF8A8A9E),
                      fontSize: 11,
                      fontWeight: widget.isActive
                          ? FontWeight.w600
                          : FontWeight.w400,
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
