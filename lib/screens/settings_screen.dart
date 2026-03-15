import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' show ImageFilter;
import '../components/glass_card.dart';
import '../components/bottom_nav.dart';
import '../components/accordion.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  bool notificationsEnabled = true;
  String language = 'ru';
  bool soundEnabled = true;

  late final AnimationController _bgAnimationController1;
  late final AnimationController _bgAnimationController2;
  late final List<AnimationController> _hoverControllers;

  final List<String> languages = ['Русский', 'English', '中文', 'Español'];

  @override
  void initState() {
    super.initState();

    _bgAnimationController1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _bgAnimationController2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _hoverControllers = List.generate(20, (index) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    ));
  }

  @override
  void dispose() {
    _bgAnimationController1.dispose();
    _bgAnimationController2.dispose();
    for (var controller in _hoverControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleTheme(BuildContext context) {
    Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
  }

  void _toggleLanguage() {
    setState(() {
      language = language == 'ru' ? 'en' : 'ru';
    });
  }

  String _getLanguageDisplay() {
    return language == 'ru' ? 'Русский' : 'English';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final paddingMultiplier = isSmallScreen ? 1.0 : 1.5;

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(isDark),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24.0 * paddingMultiplier),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(paddingMultiplier, isDark),
                    const SizedBox(height: 24),

                    // Аккордеон с настройками
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Accordion(
                        items: [
                          // Основные настройки
                          AccordionItem(
                            icon: Icons.settings,
                            iconColor: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                            title: Text(
                              'Основные настройки',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                              ),
                            ),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSwitchTile(
                                  icon: Icons.notifications,
                                  iconColor: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                                  title: 'Уведомления',
                                  value: notificationsEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      notificationsEnabled = value;
                                    });
                                  },
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildSwitchTile(
                                  icon: Icons.dark_mode,
                                  iconColor: isDark ? AppColors.vibrantPurple : const Color(0xFF8800DD),
                                  title: 'Темная тема',
                                  value: themeProvider.isDark,
                                  onChanged: (value) {
                                    _toggleTheme(context);
                                  },
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildSwitchTile(
                                  icon: Icons.volume_up,
                                  iconColor: const Color(0xFFFF1A6B),
                                  title: 'Звук',
                                  value: soundEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      soundEnabled = value;
                                    });
                                  },
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          ),

                          // Язык
                          AccordionItem(
                            icon: Icons.language,
                            iconColor: const Color(0xFF00E676),
                            title: Text(
                              'Язык',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                              ),
                            ),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: languages.map((lang) {
                                return _buildRadioTile(
                                  title: lang,
                                  value: lang,
                                  groupValue: _getLanguageDisplay(),
                                  onChanged: (value) {
                                    setState(() {
                                      language = value == 'Русский' ? 'ru' : 'en';
                                    });
                                  },
                                  isDark: isDark,
                                );
                              }).toList(),
                            ),
                          ),

                          // Конфиденциальность
                          AccordionItem(
                            icon: Icons.shield,
                            iconColor: const Color(0xFFFFA500),
                            title: Text(
                              'Конфиденциальность',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                              ),
                            ),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Управление данными и безопасность',
                                  style: TextStyle(
                                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildLinkTile(
                                  icon: Icons.data_usage,
                                  title: 'Управление данными',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.security,
                                  title: 'Безопасность',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.privacy_tip,
                                  title: 'Политика конфиденциальности',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          ),

                          // Подписка
                          AccordionItem(
                            icon: Icons.credit_card,
                            iconColor: const Color(0xFFFF6B6B),
                            title: Row(
                              children: [
                                Text(
                                  'Подписка',
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isDark
                                          ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                          : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'СКОРО',
                                    style: TextStyle(
                                      color: Color(0xFF0C0C1C),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Бесплатная версия',
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Доступно:',
                                  style: TextStyle(
                                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildFeatureTile(
                                  icon: Icons.check,
                                  title: 'Основные функции',
                                  enabled: true,
                                  isDark: isDark,
                                ),
                                _buildFeatureTile(
                                  icon: Icons.check,
                                  title: 'Уведомления',
                                  enabled: true,
                                  isDark: isDark,
                                ),
                                _buildFeatureTile(
                                  icon: Icons.close,
                                  title: 'Приоритетная поддержка',
                                  enabled: false,
                                  isDark: isDark,
                                ),
                                _buildFeatureTile(
                                  icon: Icons.close,
                                  title: 'Расширенная аналитика',
                                  enabled: false,
                                  isDark: isDark,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isDark
                                          ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                          : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: TextButton(
                                    onPressed: () {},
                                    style: TextButton.styleFrom(
                                      foregroundColor: isDark ? AppColors.cosmicBlack : Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    child: const Text('УЛУЧШИТЬ ДО PRO'),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Помощь и поддержка
                          AccordionItem(
                            icon: Icons.help,
                            iconColor: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                            title: Text(
                              'Помощь и поддержка',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                              ),
                            ),
                            content: Column(
                              children: [
                                _buildLinkTile(
                                  icon: Icons.question_answer,
                                  title: 'FAQ',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.headset_mic,
                                  title: 'Связаться с поддержкой',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.book,
                                  title: 'Руководство пользователя',
                                  onTap: () {},
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildFooter(isDark),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Navigation
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground(bool isDark) {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _bgAnimationController1,
          builder: (context, child) {
            return Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
              right: -50,
              child: Transform.scale(
                scale: 1 + _bgAnimationController1.value * 0.5,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isDark ? AppColors.electricCyan : const Color(0xFF0088DD))
                            .withValues(alpha: 0.08),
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
          animation: _bgAnimationController2,
          builder: (context, child) {
            return Positioned(
              bottom: MediaQuery.of(context).size.height * 0.1,
              left: -50,
              child: Transform.scale(
                scale: 1 + _bgAnimationController2.value * 0.5,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isDark ? AppColors.vibrantPurple : const Color(0xFF8800DD))
                            .withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeader(double paddingMultiplier, bool isDark) {
    final iconSize = 20.0 * paddingMultiplier;
    final fontSize = 20.0 * paddingMultiplier.clamp(0.8, 1.2);

    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(8 * paddingMultiplier),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : AppColors.cosmicBlack).withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                size: iconSize,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          'Настройки',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.cosmicBlack,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.1),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                fontSize: 14,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
            activeTrackColor: (isDark ? AppColors.electricCyan : const Color(0xFF0088DD)).withValues(alpha: 0.3),
            inactiveThumbColor: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
            inactiveTrackColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: value == groupValue
                    ? (isDark ? Colors.white : AppColors.cosmicBlack)
                    : (isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E)),
                fontSize: 14,
              ),
            ),
          ),
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: (newValue) {
              if (newValue != null) {
                onChanged(newValue);
              }
            },
            activeColor: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            const SizedBox(width: 48),
            Icon(
              icon,
              color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required bool enabled,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Icon(
            icon,
            color: enabled
                ? const Color(0xFF00E676)
                : (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E)),
            size: 16,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: enabled
                  ? (isDark ? Colors.white : AppColors.cosmicBlack)
                  : (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E)),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isDark) {
    return Column(
      children: [
        Text(
          'Версия приложения 2.4.1',
          style: TextStyle(
            color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '© 2026 AI City Assistant. Все права защищены.',
          style: TextStyle(
            color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}