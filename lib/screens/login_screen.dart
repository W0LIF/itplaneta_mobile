import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/gestures.dart';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';
import '../components/alert.dart';
import '../theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _captchaController = TextEditingController();

  bool _isLoading = false;
  bool _showPassword = false;
  bool _rememberMe = false;
  String? _errorMessage;
  String? _successMessage;

  // Captcha
  String _captchaValue = '';
  int _correctAnswer = 0;

  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;
  late final AnimationController _logoAnimationController;
  late final AnimationController _glowAnimationController;
  late final List<AnimationController> _particleControllers;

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

    // Initialize particle animations
    _particleControllers = List.generate(12, (index) {
      return AnimationController(
        vsync: this,
        duration: Duration(seconds: 3 + index),
      )..repeat(reverse: true);
    });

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
    _passwordController.dispose();
    _captchaController.dispose();
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    _logoAnimationController.dispose();
    _glowAnimationController.dispose();
    for (var controller in _particleControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleLogin() {
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Заполните все поля';
      });
      return;
    }

    if (!_emailController.text.contains('@')) {
      setState(() {
        _errorMessage = 'Введите корректный email с символом @';
      });
      return;
    }

    if (_captchaController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Введите ответ на капчу';
      });
      return;
    }

    if (int.tryParse(_captchaController.text) != _correctAnswer) {
      setState(() {
        _errorMessage = 'Неверный ответ на капчу';
      });
      _generateCaptcha();
      _captchaController.clear();
      return;
    }

    setState(() => _isLoading = true);

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);

        setState(() {
          _successMessage = 'Вход выполнен успешно!';
        });

        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pushReplacementNamed(context, AppRouter.onboarding);
          }
        });
      }
    });
  }

  void _handleSocialLogin() {
    setState(() => _isLoading = true);

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacementNamed(context, AppRouter.onboarding);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          _buildFloatingParticles(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogoAndTitle(),
                    const SizedBox(height: 24),

                    // Alert messages
                    if (_errorMessage != null) ...[
                      Alert.error(
                        title: 'Ошибка входа',
                        description: _errorMessage!,
                        onClose: () => setState(() => _errorMessage = null),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_successMessage != null) ...[
                      Alert.success(
                        title: 'Успешно',
                        description: _successMessage!,
                        onClose: () => setState(() => _successMessage = null),
                      ),
                      const SizedBox(height: 16),
                    ],

                    _buildLoginForm(),

                    const SizedBox(height: 16),

                    // Footer with terms
                    _buildFooter(),
                  ],
                ),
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
        Positioned.fill(
          child: CustomPaint(
            painter: LoginGridPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingParticles() {
    return Stack(
      children: List.generate(12, (index) {
        final left = 10 + (index * 8) % 90;
        final top = 15 + (index % 4) * 20;

        return AnimatedBuilder(
          animation: _particleControllers[index],
          builder: (context, child) {
            return Positioned(
              left: left.toDouble() / 100 * MediaQuery.of(context).size.width,
              top: top.toDouble() / 100 * MediaQuery.of(context).size.height,
              child: Transform.translate(
                offset: Offset(0, -30 * _particleControllers[index].value),
                child: Opacity(
                  opacity: 0.3 + 0.7 * _particleControllers[index].value,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.electricCyan,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricCyan.withValues(alpha: 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildLogoAndTitle() {
    return Column(
      children: [
        AnimatedBuilder(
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
        ),
        const SizedBox(height: 16),
        const Text(
          'AI Помощник',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Твой персональный гид по городу',
          style: TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Email поле
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Email', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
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
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF8A8A9E), size: 20),
                    hintText: 'your@email.com',
                    hintStyle: const TextStyle(color: Color(0xFF8A8A9E)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Пароль поле
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Пароль', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF8A8A9E), size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility,
                          color: const Color(0xFF8A8A9E), size: 20),
                      onPressed: () => setState(() => _showPassword = !_showPassword),
                    ),
                    hintText: '••••••••',
                    hintStyle: const TextStyle(color: Color(0xFF8A8A9E)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Забыли пароль
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRouter.forgotPassword),
              child: const Text(
                'Забыли пароль?',
                style: TextStyle(color: Color(0xFF00F0FF), fontSize: 14),
              ),
            ),
          ),

          // Captcha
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
                          color: const Color(0xFF00F0FF).withOpacity(0.3),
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

          // Кнопка входа
          NeoButton(
            onPressed: _isLoading ? null : _handleLogin,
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
                const Text('ВХОД...'),
              ],
            )
                : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('ВОЙТИ'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Divider
          Row(
            children: [
              Expanded(child: Container(height: 1, color: Colors.white.withOpacity(0.1))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'или',
                  style: TextStyle(color: const Color(0xFF8A8A9E), fontSize: 14),
                ),
              ),
              Expanded(child: Container(height: 1, color: Colors.white.withOpacity(0.1))),
            ],
          ),
          const SizedBox(height: 16),

          // Google Login
          GestureDetector(
            onTap: _handleSocialLogin,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A3C),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.g_mobiledata,
                    color: const Color(0xFF00F0FF),
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Войти через Google',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Demo Button
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRouter.demo),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF00F0FF).withOpacity(0.3),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  'Попробовать демо-версию',
                  style: TextStyle(
                    color: Color(0xFF00F0FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Register link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Нет аккаунта? ', style: TextStyle(color: Color(0xFFB0B0C0), fontSize: 14)),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRouter.register),
                child: const Text(
                  'Зарегистрироваться',
                  style: TextStyle(color: Color(0xFF00F0FF), fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Column(
            children: [
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(color: Color(0xFF8A8A9E), fontSize: 12),
                  children: [
                    const TextSpan(text: 'Продолжая, вы соглашаетесь с '),
                    TextSpan(
                      text: 'Условиями использования',
                      style: const TextStyle(color: Color(0xFF00F0FF)),
                      recognizer: TapGestureRecognizer()..onTap = () {
                        // TODO: Open terms
                      },
                    ),
                    const TextSpan(text: ' и '),
                    TextSpan(
                      text: 'Политикой конфиденциальности',
                      style: const TextStyle(color: Color(0xFF00F0FF)),
                      recognizer: TapGestureRecognizer()..onTap = () {
                        // TODO: Open privacy policy
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LoginGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    const spacing = 60.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}