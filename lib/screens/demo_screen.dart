import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../theme/app_colors.dart';
import '../models/demo_feature.dart';

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> with TickerProviderStateMixin {
  bool _showLimitModal = false;
  int _demoUsage = 0;
  final int _demoLimit = 3;

  late final AnimationController _bgAnimation;
  late final AnimationController _modalAnimation;

  List<DemoFeature> _demoFeatures = [];

  @override
  void initState() {
    super.initState();

    _bgAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _modalAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _initFeatures();
  }

  void _initFeatures() {
    _demoFeatures = [
      DemoFeature(
        icon: Icons.chat_bubble_outline,
        title: 'Чат с AI',
        description: 'До 3 вопросов',
        available: true,
        action: () => _handleDemoAction('/chat'),
      ),
      DemoFeature(
        icon: Icons.map_outlined,
        title: 'Карта города',
        description: 'Просмотр только',
        available: true,
        action: () => _handleDemoAction('/map'),
      ),
      DemoFeature(
        icon: Icons.calendar_today_outlined,
        title: 'Планировщик',
        description: 'Только просмотр',
        available: false,
        action: () => _showLimitModalDialog(),
      ),
    ];
  }

  void _handleDemoAction(String path) {
    if (_demoUsage >= _demoLimit) {
      _showLimitModalDialog();
    } else {
      setState(() {
        _demoUsage++;
      });
      Navigator.pushNamed(context, path);
    }
  }

  void _showLimitModalDialog() {
    HapticFeedback.heavyImpact();
    setState(() {
      _showLimitModal = true;
    });
    _modalAnimation.forward();
  }

  void _hideLimitModal() {
    _modalAnimation.reverse().then((_) {
      setState(() {
        _showLimitModal = false;
      });
    });
  }

  @override
  void dispose() {
    _bgAnimation.dispose();
    _modalAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cosmicBlack,
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildDemoProgress(),
                  const SizedBox(height: 24),
                  _buildInfoBanner(),
                  const SizedBox(height: 24),
                  _buildFeaturesList(),
                  const SizedBox(height: 32),
                  _buildRegisterCTA(),
                ],
              ),
            ),
          ),
          if (_showLimitModal) _buildLimitModal(),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _bgAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -MediaQuery.of(context).size.height * 0.1,
              right: -MediaQuery.of(context).size.width * 0.1,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.width * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.electricCyan.withOpacity(0.15 * (0.7 + 0.3 * _bgAnimation.value)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.auto_awesome,
                  color: AppColors.cosmicBlack,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Демо-версия',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Осталось попыток: ${_demoLimit - _demoUsage}',
                  style: const TextStyle(
                    color: AppColors.microText,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF2A2A3C),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close,
              color: AppColors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoProgress() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Использовано',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),
              Text(
                '$_demoUsage/$_demoLimit',
                style: const TextStyle(
                  color: AppColors.electricCyan,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: _demoUsage / _demoLimit,
                    ),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Container(
                        width: constraints.maxWidth * value,
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              child: const Icon(
                Icons.info_outline,
                color: AppColors.electricCyan,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ограниченный доступ',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Создайте аккаунт для полного доступа ко всем функциям приложения',
                    style: TextStyle(
                      color: AppColors.lightGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Доступные функции',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(_demoFeatures.length, (index) {
          final feature = _demoFeatures[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 500 + (index * 100)),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: _buildFeatureItem(feature),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFeatureItem(DemoFeature feature) {
    return Opacity(
      opacity: feature.available ? 1.0 : 0.6,
      child: GestureDetector(
        onTap: feature.available ? feature.action : null,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: feature.available
                      ? const LinearGradient(
                    colors: [
                      Color(0x3300F0FF),
                      Color(0x33AA00FF),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : null,
                  color: feature.available ? null : const Color(0xFF1A1A2E),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  feature.icon,
                  color: feature.available ? AppColors.electricCyan : AppColors.microText,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feature.title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      feature.description,
                      style: const TextStyle(
                        color: AppColors.microText,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (!feature.available)
                const Icon(
                  Icons.lock_outline,
                  color: AppColors.microText,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterCTA() {
    return Column(
      children: [
        NeoButton(
          child: const Text(
            'СОЗДАТЬ АККАУНТ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          onPressed: () => Navigator.pushNamed(context, '/register'),
          variant: NeoButtonVariant.primary,
          size: NeoButtonSize.lg,
          isLarge: true,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, '/login'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.lightGray,
          ),
          child: const Text(
            'Уже есть аккаунт? Войти',
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildLimitModal() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: _hideLimitModal,
        child: Container(
          color: Colors.black.withOpacity(0.8),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: AnimatedBuilder(
                animation: _modalAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 0.9 + (0.1 * _modalAnimation.value),
                    child: Opacity(
                      opacity: _modalAnimation.value,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.85,
                        margin: const EdgeInsets.all(24),
                        child: GlassCard(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppColors.vibrantPurple, Color(0xFFFF0080)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.lock_outline,
                                    color: AppColors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Лимит исчерпан',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Создайте аккаунт для полного доступа ко всем функциям',
                                style: TextStyle(
                                  color: AppColors.lightGray,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              NeoButton(
                                child: const Text(
                                  'ЗАРЕГИСТРИРОВАТЬСЯ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                onPressed: () {
                                  _hideLimitModal();
                                  Navigator.pushNamed(context, '/register');
                                },
                                variant: NeoButtonVariant.primary,
                                size: NeoButtonSize.lg,
                                isLarge: true,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _hideLimitModal,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.lightGray,
                                ),
                                child: const Text('Закрыть'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}