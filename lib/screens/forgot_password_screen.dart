import 'package:flutter/material.dart';
import 'dart:math';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';
import '../theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _captchaController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;
  String _captchaValue = '';
  int _correctAnswer = 0;

  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;
  late final AnimationController _logoAnimationController;
  late final AnimationController _glowAnimationController;
  late final AnimationController _successAnimationController;

  @override
  void initState() {
    super.initState();

    _bgAnimation1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _bgAnimation2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _logoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _glowAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _successAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _generateCaptcha();
  }

  void _generateCaptcha() {
    final random = Random();
    final num1 = random.nextInt(10);
    final num2 = random.nextInt(10);
    setState(() {
      _captchaValue = '$num1 + $num2';
      _correctAnswer = num1 + num2;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _captchaController.dispose();
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    _logoAnimationController.dispose();
    _glowAnimationController.dispose();
    _successAnimationController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    if (_emailController.text.isEmpty) {
      _showSnackBar('Введите email');
      return;
    }

    if (!_isValidEmail(_emailController.text)) {
      _showSnackBar('Введите корректный email с символом @');
      return;
    }

    if (_captchaController.text.isEmpty) {
      _showSnackBar('Введите ответ на капчу');
      return;
    }

    if (int.tryParse(_captchaController.text) != _correctAnswer) {
      _showSnackBar('Неверный ответ на капчу');
      _generateCaptcha();
      _captchaController.clear();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _emailSent = true;
        });
        _successAnimationController.forward();
      }
    });
  }

  void _handleResendEmail() {
    setState(() {
      _emailSent = false;
      _emailController.clear();
      _captchaController.clear();
      _successAnimationController.reset();
    });
    _generateCaptcha();
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFFF1A6B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: _buildContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _bgAnimation1,
          builder: (context, child) {
            return Positioned(
              top: -MediaQuery.of(context).size.height * 0.1,
              right: -50,
              child: Transform.scale(
                scale: 1 + _bgAnimation1.value * 0.5,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.electricCyan
                            .withValues(alpha: 0.15 * _bgAnimation1.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        AnimatedBuilder(
          animation: _bgAnimation2,
          builder: (context, child) {
            return Positioned(
              bottom: -MediaQuery.of(context).size.height * 0.1,
              left: -50,
              child: Transform.scale(
                scale: 1 + _bgAnimation2.value * 0.5,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.vibrantPurple
                            .withValues(alpha: 0.15 * _bgAnimation2.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        // Grid pattern
        Positioned.fill(
          child: CustomPaint(
            painter: ForgotPasswordGridPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Back Button
        _buildBackButton(),
        const SizedBox(height: 24),

        // Main Card
        _buildMainCard(),
      ],
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () {
          Navigator.pushReplacementNamed(context, AppRouter.login);
        },
        icon: const Icon(
          Icons.arrow_back,
          color: Color(0xFFB0B0C0),
          size: 20,
        ),
        label: const Text(
          'Назад к входу',
          style: TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 14,
          ),
        ),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    return Column(
      children: [
        // Icon & Title
        _buildIconAndTitle(),

        const SizedBox(height: 24),

        // Form or Success
        _emailSent ? _buildSuccessCard() : _buildFormCard(),
      ],
    );
  }

  Widget _buildIconAndTitle() {
    return Column(
      children: [
        // Animated Icon
        !_emailSent
            ? _buildResetIcon()
            : _buildSuccessIcon(),

        const SizedBox(height: 24),

        // Title
        Text(
          _emailSent ? 'Письмо отправлено!' : 'Восстановление пароля',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 8),

        // Subtitle
        Text(
          _emailSent
              ? 'Проверьте свою почту для сброса пароля'
              : 'Введите email для получения ссылки',
          style: const TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResetIcon() {
    return AnimatedBuilder(
      animation: Listenable.merge([_logoAnimationController, _glowAnimationController]),
      builder: (context, child) {
        return Stack(
          children: [
            // Rotating logo
            Transform.rotate(
              angle: _logoAnimationController.value * 2 * pi,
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
                    Icons.auto_awesome,
                    color: Color(0xFF0C0C1C),
                    size: 40,
                  ),
                ),
              ),
            ),

            // Glow effect
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF00F0FF)
                          .withValues(alpha: 0.3 * _glowAnimationController.value),
                      const Color(0xFFAA00FF)
                          .withValues(alpha: 0.3 * _glowAnimationController.value),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F0FF)
                          .withValues(alpha: 0.3 * _glowAnimationController.value),
                      blurRadius: 20 + (10 * _glowAnimationController.value),
                      spreadRadius: 5 * _glowAnimationController.value,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSuccessIcon() {
    return AnimatedBuilder(
      animation: _successAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: Curves.elasticOut.transform(_successAnimationController.value),
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00E676), Color(0xFF00AA55)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormCard() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Email Input
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Email',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: Color(0xFF8A8A9E),
                      size: 20,
                    ),
                    hintText: 'your@email.com',
                    hintStyle: const TextStyle(color: Color(0xFF8A8A9E)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Captcha Input (ДОБАВЛЕНО)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Проверка безопасности',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Captcha display
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.electricCyan.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _captchaValue,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Captcha input
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A3C),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _captchaController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: '=',
                          hintStyle: const TextStyle(color: Color(0xFF8A8A9E)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF00F0FF),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Send Button
          NeoButton(
            onPressed: _isLoading ? null : _handleResetPassword,
            variant: NeoButtonVariant.primary,
            size: NeoButtonSize.lg,
            width: double.infinity,
            child: _isLoading
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF0C0C1C),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('ОТПРАВКА...'),
              ],
            )
                : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('ОТПРАВИТЬ ССЫЛКУ'),
                SizedBox(width: 8),
                Icon(Icons.send, size: 20),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Info Text
          const Text(
            'Мы отправим инструкции по восстановлению пароля на указанный email',
            style: TextStyle(
              color: Color(0xFF8A8A9E),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Mail Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.email_outlined,
                color: Color(0xFF00F0FF),
                size: 32,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Email info
          Column(
            children: [
              const Text(
                'Письмо отправлено на:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _emailController.text,
                style: const TextStyle(
                  color: Color(0xFF00F0FF),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Instructions
          Column(
            children: [
              const Text(
                'Перейдите по ссылке в письме для создания нового пароля',
                style: TextStyle(
                  color: Color(0xFFB0B0C0),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Если письмо не пришло в течение 5 минут, проверьте папку «Спам»',
                style: TextStyle(
                  color: Color(0xFFB0B0C0),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Action Buttons
          Column(
            children: [
              NeoButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRouter.login);
                },
                variant: NeoButtonVariant.primary,
                size: NeoButtonSize.lg,
                width: double.infinity,
                child: const Text('ВЕРНУТЬСЯ К ВХОДУ'),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: _handleResendEmail,
                child: const Text(
                  'Отправить повторно',
                  style: TextStyle(
                    color: Color(0xFF00F0FF),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Grid pattern painter
class ForgotPasswordGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    const spacing = 60.0;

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