import 'package:flutter/material.dart';
import 'package:provider/provider.dart';  // ✅ Добавить импорт
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';
import 'dart:ui' show ImageFilter;
import '../components/alert.dart';
import '../providers/auth_provider.dart';  // ✅ Добавить импорт

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _agreedToTerms = false;

  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;
  late final AnimationController _logoAnimationController;

  @override
  void initState() {
    super.initState();

    _bgAnimation1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _bgAnimation2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _logoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    _logoAnimationController.dispose();
    super.dispose();
  }

  // ✅ ИСПРАВЛЕНО: используем AuthProvider
  void _handleRegister() async {
    // Валидация
    if (!_agreedToTerms) {
      _showError('Пожалуйста, согласитесь с условиями использования');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Пароли не совпадают');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.register(
      email: _emailController.text,
      password: _passwordController.text,
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
      phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
    );

    if (success && mounted) {
      _showSuccess('Регистрация успешна!');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRouter.hub);
        }
      });
    } else if (mounted) {
      _showError(authProvider.error ?? 'Ошибка регистрации');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSocialRegister(String provider) {
    _showError('Вход через $provider временно недоступен');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          ..._buildParticles(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: _buildContent(authProvider),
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
            painter: GridPatternPainter(),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildParticles() {
    return List.generate(12, (index) {
      final left = 10.0 + (index * 8) % 80;
      final top = 15.0 + (index % 4) * 20;

      return Positioned(
        left: left,
        top: top,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.3, end: 1.0),
          duration: Duration(seconds: 3 + index),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, -30 * (1 - value)),
              child: Container(
                width: 8 * value,
                height: 8 * value,
                decoration: BoxDecoration(
                  color: const Color(0xFFAA00FF).withOpacity(0.3 * value),
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildContent(AuthProvider authProvider) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLogoAndTitle(),
        const SizedBox(height: 24),

        if (authProvider.error != null) ...[
          Alert.error(
            title: 'Ошибка регистрации',
            description: authProvider.error!,
            onClose: () => authProvider.clearError(),
          ),
          const SizedBox(height: 16),
        ],

        _buildRegisterForm(authProvider.isLoading),
      ],
    );
  }

  Widget _buildLogoAndTitle() {
    return Column(
      children: [
        Stack(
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
                    Icons.auto_awesome,
                    color: Color(0xFF0C0C1C),
                    size: 40,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.5, end: 1.0),
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF00F0FF).withOpacity(0.3 * value),
                          const Color(0xFFAA00FF).withOpacity(0.3 * value),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withOpacity(0.3 * value),
                          blurRadius: 20 * value,
                          spreadRadius: 5 * value,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Создать аккаунт',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Присоединяйся к AI городскому помощнику',
          style: TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRegisterForm(bool isLoading) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildInputField(
              label: 'Имя',
              icon: Icons.person_outline,
              controller: _nameController,
              enabled: !isLoading,
              validator: (value) {
                return null; // Имя необязательное
              },
            ),
            const SizedBox(height: 16),

            _buildInputField(
              label: 'Email',
              icon: Icons.email_outlined,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !isLoading,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите email';
                }
                if (!value.contains('@')) {
                  return 'Введите корректный email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            _buildInputField(
              label: 'Телефон',
              icon: Icons.phone_outlined,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              enabled: !isLoading,
              validator: (value) {
                return null; // Телефон необязательный
              },
            ),
            const SizedBox(height: 16),

            _buildInputField(
              label: 'Пароль',
              icon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: !_showPassword,
              enabled: !isLoading,
              suffixIcon: IconButton(
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0xFF8A8A9E),
                  size: 20,
                ),
                onPressed: isLoading ? null : () {
                  setState(() {
                    _showPassword = !_showPassword;
                  });
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите пароль';
                }
                if (value.length < 6) {
                  return 'Пароль должен быть не менее 6 символов';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            _buildInputField(
              label: 'Подтверждение пароля',
              icon: Icons.lock_outline,
              controller: _confirmPasswordController,
              obscureText: !_showConfirmPassword,
              enabled: !isLoading,
              suffixIcon: IconButton(
                icon: Icon(
                  _showConfirmPassword ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0xFF8A8A9E),
                  size: 20,
                ),
                onPressed: isLoading ? null : () {
                  setState(() {
                    _showConfirmPassword = !_showConfirmPassword;
                  });
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Подтвердите пароль';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            _buildTermsCheckbox(isLoading),
            const SizedBox(height: 24),

            _buildRegisterButton(isLoading),
            const SizedBox(height: 24),

            _buildDivider(),
            const SizedBox(height: 24),

            _buildSocialButtons(isLoading),
            const SizedBox(height: 16),

            _buildLoginLink(isLoading),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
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
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            style: const TextStyle(color: Colors.white),
            enabled: enabled,
            validator: validator,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF8A8A9E), size: 20),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsCheckbox(bool isLoading) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: isLoading ? null : () {
            setState(() {
              _agreedToTerms = !_agreedToTerms;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: _agreedToTerms
                  ? const LinearGradient(
                colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
              )
                  : null,
              color: _agreedToTerms ? null : Colors.transparent,
              border: Border.all(
                color: _agreedToTerms
                    ? Colors.transparent
                    : const Color(0xFF8A8A9E),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _agreedToTerms
                ? const Icon(
              Icons.check,
              color: Color(0xFF0C0C1C),
              size: 16,
            )
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFFB0B0C0),
                fontSize: 14,
                height: 1.4,
              ),
              children: [
                const TextSpan(text: 'Я соглашаюсь с '),
                TextSpan(
                  text: 'Условиями использования',
                  style: const TextStyle(
                    color: Color(0xFF00F0FF),
                  ),
                  recognizer: null,
                ),
                const TextSpan(text: ' и '),
                TextSpan(
                  text: 'Политикой конфиденциальности',
                  style: const TextStyle(
                    color: Color(0xFF00F0FF),
                  ),
                  recognizer: null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton(bool isLoading) {
    return NeoButton(
      onPressed: isLoading ? null : _handleRegister,
      variant: NeoButtonVariant.primary,
      size: NeoButtonSize.lg,
      width: double.infinity,
      child: isLoading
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
          const Text('РЕГИСТРАЦИЯ...'),
        ],
      )
          : const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('ЗАРЕГИСТРИРОВАТЬСЯ'),
          SizedBox(width: 8),
          Icon(Icons.arrow_forward, size: 20),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'или',
            style: TextStyle(
              color: const Color(0xFF8A8A9E),
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButtons(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: _buildSocialButton(
            icon: Icons.g_mobiledata,
            label: 'Google',
            onTap: isLoading ? null : () => _handleSocialRegister('google'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSocialButton(
            icon: Icons.apple,
            label: 'Apple',
            onTap: isLoading ? null : () => _handleSocialRegister('apple'),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A3C),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink(bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Уже есть аккаунт? ',
          style: TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: isLoading ? null : () {
            Navigator.pushReplacementNamed(context, AppRouter.login);
          },
          child: const Text(
            'Войти',
            style: TextStyle(
              color: Color(0xFF00F0FF),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// Grid pattern painter
class GridPatternPainter extends CustomPainter {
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