import 'package:flutter/material.dart';
import '../components/glass_card.dart';
import '../components/bottom_nav.dart';
import '../components/accordion.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  bool notificationsEnabled = true;
  bool darkMode = true;
  bool soundEnabled = true;
  String selectedLanguage = 'Русский';

  late final AnimationController _bgAnimationController1;
  late final AnimationController _bgAnimationController2;

  final List<String> languages = ['Русский', 'English', '中文', 'Español'];

  @override
  void initState() {
    super.initState();

    _bgAnimationController1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _bgAnimationController2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _bgAnimationController1.dispose();
    _bgAnimationController2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final paddingMultiplier = isSmallScreen ? 1.0 : 1.5;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24.0 * paddingMultiplier),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(paddingMultiplier),
                    const SizedBox(height: 24),

                    // Аккордеон с настройками
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Accordion(
                        items: [
                          // Основные настройки
                          AccordionItem(
                            icon: Icons.settings,
                            iconColor: const Color(0xFF00F0FF),
                            title: const Text('Основные настройки'),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSwitchTile(
                                  icon: Icons.notifications,
                                  iconColor: const Color(0xFF00F0FF),
                                  title: 'Уведомления',
                                  value: notificationsEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      notificationsEnabled = value;
                                    });
                                  },
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildSwitchTile(
                                  icon: Icons.dark_mode,
                                  iconColor: const Color(0xFFAA00FF),
                                  title: 'Темная тема',
                                  value: darkMode,
                                  onChanged: (value) {
                                    setState(() {
                                      darkMode = value;
                                    });
                                  },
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
                                ),
                              ],
                            ),
                          ),

                          // Язык
                          AccordionItem(
                            icon: Icons.language,
                            iconColor: const Color(0xFF00E676),
                            title: const Text('Язык'),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: languages.map((language) {
                                return _buildRadioTile(
                                  title: language,
                                  value: language,
                                  groupValue: selectedLanguage,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedLanguage = value;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ),

                          // Конфиденциальность
                          AccordionItem(
                            icon: Icons.shield,
                            iconColor: const Color(0xFFFFA500),
                            title: const Text('Конфиденциальность'),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Управление данными и безопасность',
                                  style: TextStyle(
                                    color: Color(0xFFB0B0C0),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildLinkTile(
                                  icon: Icons.data_usage,
                                  title: 'Управление данными',
                                  onTap: () {},
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.security,
                                  title: 'Безопасность',
                                  onTap: () {},
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.privacy_tip,
                                  title: 'Политика конфиденциальности',
                                  onTap: () {},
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
                                const Text('Подписка'),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'PRO',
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
                                const Text(
                                  'Бесплатная версия',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Доступно:',
                                  style: TextStyle(
                                    color: Color(0xFFB0B0C0),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildFeatureTile(
                                  icon: Icons.check,
                                  title: 'Основные функции',
                                ),
                                _buildFeatureTile(
                                  icon: Icons.check,
                                  title: 'Уведомления',
                                ),
                                _buildFeatureTile(
                                  icon: Icons.close,
                                  title: 'Приоритетная поддержка',
                                  enabled: false,
                                ),
                                _buildFeatureTile(
                                  icon: Icons.close,
                                  title: 'Расширенная аналитика',
                                  enabled: false,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: TextButton(
                                    onPressed: () {},
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFF0C0C1C),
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
                            iconColor: const Color(0xFF8A8A9E),
                            title: const Text('Помощь и поддержка'),
                            content: Column(
                              children: [
                                _buildLinkTile(
                                  icon: Icons.question_answer,
                                  title: 'FAQ',
                                  onTap: () {},
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.headset_mic,
                                  title: 'Связаться с поддержкой',
                                  onTap: () {},
                                ),
                                const Divider(color: Color(0xFF2A2A3C)),
                                _buildLinkTile(
                                  icon: Icons.book,
                                  title: 'Руководство пользователя',
                                  onTap: () {},
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildFooter(),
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

  Widget _buildAnimatedBackground() {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _bgAnimationController1,
          builder: (context, child) {
            return Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
              right: -50,
              child: Transform.scale(
                scale: 1 + _bgAnimationController1.value * 0.3,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00F0FF).withOpacity(0.08),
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
                scale: 1 + _bgAnimationController2.value * 0.3,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFAA00FF).withOpacity(0.08),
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

  Widget _buildHeader(double paddingMultiplier) {
    final iconSize = 20.0 * paddingMultiplier;
    final fontSize = 20.0 * paddingMultiplier.clamp(0.8, 1.2);

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            padding: EdgeInsets.all(8 * paddingMultiplier),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          'Настройки',
          style: TextStyle(
            color: Colors.white,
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
              color: iconColor.withOpacity(0.1),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF00F0FF),
            activeTrackColor: const Color(0xFF00F0FF).withOpacity(0.3),
            inactiveThumbColor: const Color(0xFF8A8A9E),
            inactiveTrackColor: Colors.white.withOpacity(0.1),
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
                color: value == groupValue ? Colors.white : const Color(0xFFB0B0C0),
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
            activeColor: const Color(0xFF00F0FF),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            const SizedBox(width: 48),
            Icon(icon, color: const Color(0xFF8A8A9E), size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF8A8A9E),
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
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Icon(
            icon,
            color: enabled ? const Color(0xFF00E676) : const Color(0xFF8A8A9E),
            size: 16,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: enabled ? Colors.white : const Color(0xFF8A8A9E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Text(
          'Версия приложения 2.4.1',
          style: TextStyle(
            color: Color(0xFF8A8A9E),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '© 2026 AI City Assistant. Все права защищены.',
          style: TextStyle(
            color: Color(0xFF8A8A9E),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}