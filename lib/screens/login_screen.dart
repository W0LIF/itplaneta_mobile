import 'package:flutter/material.dart';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';
import '../components/alert.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _showPassword = false;
  bool _rememberMe = false;
  String? _errorMessage;
  String? _successMessage;

  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;
  late final AnimationController _logoAnimationController;

  @override
  void initState() {
    super.initState();
    _bgAnimation1 = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _bgAnimation2 = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _logoAnimationController = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    _logoAnimationController.dispose();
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

    if (_passwordController.text.length < 6) {
      setState(() {
        _errorMessage = 'Пароль должен быть не менее 6 символов';
      });
      return;
    }

    setState(() => _isLoading = true);

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);

        // Для демонстрации - показываем успех, потом переходим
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogoAndTitle(),
                    const SizedBox(height: 24),

                    // 👇 Alert messages
                    if (_errorMessage != null) ...[
                      Alert.error(
                        title: 'Ошибка входа',
                        description: _errorMessage,
                        onClose: () => setState(() => _errorMessage = null),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_successMessage != null) ...[
                      Alert.success(
                        title: 'Успешно',
                        description: _successMessage,
                        onClose: () => setState(() => _successMessage = null),
                      ),
                      const SizedBox(height: 16),
                    ],

                    _buildLoginForm(),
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
                scale: 1 + _bgAnimation1.value * 0.3,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00F0FF).withOpacity(0.15),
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
                scale: 1 + _bgAnimation2.value * 0.3,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFAA00FF).withOpacity(0.15),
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

  Widget _buildLogoAndTitle() {
    return Column(
      children: [
        RotationTransition(
          turns: _logoAnimationController,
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
                Icons.location_city,
                color: Color(0xFF0C0C1C),
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Добро пожаловать!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Войдите в свой аккаунт',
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
                      icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility, color: const Color(0xFF8A8A9E), size: 20),
                      onPressed: () => setState(() => _showPassword = !_showPassword),
                    ),
                    hintText: '••••••••',
                    hintStyle: const TextStyle(color: Color(0xFF8A8A9E)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Запомнить меня и забыли пароль
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: _rememberMe ? const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)]) : null,
                        color: _rememberMe ? null : Colors.transparent,
                        border: Border.all(color: _rememberMe ? Colors.transparent : const Color(0xFF8A8A9E), width: 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: _rememberMe ? const Icon(Icons.check, color: Color(0xFF0C0C1C), size: 14) : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Запомнить меня', style: TextStyle(color: Color(0xFFB0B0C0), fontSize: 14)),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRouter.forgotPassword),
                child: const Text('Забыли пароль?', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 14)),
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
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0C0C1C)))),
                const SizedBox(width: 12),
                const Text('ВХОД...'),
              ],
            )
                : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text('ВОЙТИ'), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 20)],
            ),
          ),
          const SizedBox(height: 16),

          // Ссылка на регистрацию
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Нет аккаунта? ', style: TextStyle(color: Color(0xFFB0B0C0), fontSize: 14)),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRouter.register),
                child: const Text('Зарегистрироваться', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LoginGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.03)..strokeWidth = 1;
    const spacing = 60.0;
    for (double x = 0; x < size.width; x += spacing) canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y < size.height; y += spacing) canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}