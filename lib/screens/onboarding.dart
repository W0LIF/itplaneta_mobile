import 'package:flutter/material.dart';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> with TickerProviderStateMixin {
  final String city = 'Самара';
  final String district = 'Октябрьский район';
  final String street = 'улица Ново-Садовая';

  late final AnimationController _mapAnimationController;
  late final AnimationController _pinAnimationController;
  late final AnimationController _contentAnimationController;

  @override
  void initState() {
    super.initState();

    _mapAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _pinAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _contentAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _mapAnimationController.dispose();
    _pinAnimationController.dispose();
    _contentAnimationController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    Navigator.pushReplacementNamed(context, AppRouter.hub);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          // Animated background map
          _buildAnimatedBackground(),

          // Pulsating points
          ..._buildPulsatingPoints(),

          // Content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: SingleChildScrollView(
                  child: _buildContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _mapAnimationController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                const Color(0xFF00F0FF).withOpacity(0.15 * _mapAnimationController.value),
                Colors.transparent,
              ],
              radius: 0.8,
            ),
          ),
          child: CustomPaint(
            painter: GridPainter(
              opacity: 0.03 * _mapAnimationController.value,
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPulsatingPoints() {
    return List.generate(8, (index) {
      final left = 20.0 + (index * 12) % 80;
      final top = 30.0 + (index % 3) * 20;

      return Positioned(
        left: left,
        top: top,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: 1.0),
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Container(
              width: 12 * value,
              height: 12 * value,
              decoration: BoxDecoration(
                color: const Color(0xFF00F0FF).withOpacity(0.5 * (2 - value)),
                shape: BoxShape.circle,
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildContent() {
    return FadeTransition(
      opacity: _contentAnimationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _contentAnimationController,
          curve: Curves.easeOut,
        )),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            // Main card
            GlassCard(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  // Animated pin
                  RotationTransition(
                    turns: _pinAnimationController,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.location_on,
                          color: Color(0xFF0C0C1C),
                          size: 40,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Привет!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Похоже, ты в $city?',
                    style: const TextStyle(
                      color: Color(0xFF00F0FF),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Location info
                  Column(
                    children: [
                      Text(
                        district,
                        style: const TextStyle(
                          color: Color(0xFFB0B0C0),
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        street,
                        style: const TextStyle(
                          color: Color(0xFFB0B0C0),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Buttons
                  Column(
                    children: [
                      NeoButton(
                        onPressed: _handleConfirm,
                        variant: NeoButtonVariant.primary,
                        size: NeoButtonSize.lg,
                        width: double.infinity,
                        child: const Text('ДА, ЭТО МОЙ ГОРОД'),
                      ),
                      const SizedBox(height: 16),
                      NeoButton(
                        variant: NeoButtonVariant.primary,
                        size: NeoButtonSize.lg,
                        width: double.infinity,
                        child: const Text('ВЫБРАТЬ ДРУГОЙ'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Footer text
            const Text(
              'AI городской помощник — твой персональный гид',
              style: TextStyle(
                color: Color(0xFF8A8A9E),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for grid background
class GridPainter extends CustomPainter {
  final double opacity;

  GridPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..strokeWidth = 1;

    const spacing = 40.0;

    // Draw vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}