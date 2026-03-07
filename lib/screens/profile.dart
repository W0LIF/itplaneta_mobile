import 'package:flutter/material.dart';
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../components/bottom_nav.dart';
import '../router.dart';
import 'settings_screen.dart';
import '../components/accordion.dart';
import '../components/alert_dialog.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> with TickerProviderStateMixin {
  String selectedCity = 'Самара';
  // 👈 Убираем _showLogoutDialog так как он больше не нужен

  final List<String> cities = ['Москва', 'Санкт-Петербург', 'Самара'];

  late final List<StatItem> stats = [
    StatItem(label: 'Запросов', value: 342, icon: Icons.calendar_today, color: const Color(0xFF00F0FF)),
    StatItem(label: 'Сохранено', value: 15, icon: Icons.star, color: const Color(0xFFAA00FF)),
    StatItem(label: 'Задач решено', value: 28, icon: Icons.check, color: const Color(0xFF00E676)),
    StatItem(label: 'Дней подряд', value: 7, icon: Icons.emoji_events, color: const Color(0xFFFF1A6B)),
  ];

  final List<Achievement> achievements = [
    Achievement(title: 'Новичок', description: 'Первый запрос', unlocked: true),
    Achievement(title: 'Горожанин', description: '100 запросов', unlocked: true),
    Achievement(title: 'Эксперт', description: '500 запросов', unlocked: false),
    Achievement(title: 'Помощник', description: 'Помог 10 друзьям', unlocked: true),
  ];

  late final AnimationController _bgAnimationController1;
  late final AnimationController _bgAnimationController2;
  late final AnimationController _progressAnimationController;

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

    _progressAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _bgAnimationController1.dispose();
    _bgAnimationController2.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isMediumScreen = screenWidth >= 600 && screenWidth < 900;
    final paddingMultiplier = isSmallScreen ? 1.0 : (isMediumScreen ? 1.5 : 2.0);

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
                    _buildProfileCard(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildStatsGrid(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildActivityProgress(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildAchievements(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildQuickSettings(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildLogoutButton(paddingMultiplier),
                    const SizedBox(height: 24),
                    _buildFooter(), // 👈 Этот метод должен быть определен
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
                        const Color(0xFF00F0FF).withValues(alpha: 0.08),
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
                        const Color(0xFFAA00FF).withValues(alpha: 0.08),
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pushReplacementNamed(context, AppRouter.hub);
          },
          child: Container(
            padding: EdgeInsets.all(8 * paddingMultiplier),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ),
        Text(
          'Личный кабинет',
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        GestureDetector(
          onTap: _navigateToSettings,
          child: Container(
            padding: EdgeInsets.all(8 * paddingMultiplier),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.settings,
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(double paddingMultiplier) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return GlassCard(
      padding: EdgeInsets.all(24 * paddingMultiplier),
      child: isSmallScreen
          ? Column(
        children: [
          _buildAvatar(),
          const SizedBox(height: 20),
          _buildUserInfo(),
        ],
      )
          : Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAvatar(),
          const SizedBox(width: 20),
          Expanded(child: _buildUserInfo()),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () {
              // Camera logic
            },
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFAA00FF),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Александр Петров',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'alex.petrov@mail.ru',
          style: TextStyle(
            color: Color(0xFFB0B0C0),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),

        // City selector
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                color: Color(0xFF00F0FF),
                size: 14,
              ),
              const SizedBox(width: 4),
              DropdownButton<String>(
                value: selectedCity,
                dropdownColor: const Color(0xFF1A1A2E),
                underline: const SizedBox(),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: 16,
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
                items: cities.map((String city) {
                  return DropdownMenuItem<String>(
                    value: city,
                    child: Text(city),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedCity = newValue;
                    });
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Last activity
        Row(
          children: [
            const Icon(
              Icons.access_time,
              color: Color(0xFF8A8A9E),
              size: 12,
            ),
            const SizedBox(width: 4),
            const Text(
              'Активность: Сегодня в 14:32',
              style: TextStyle(
                color: Color(0xFF8A8A9E),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid(double paddingMultiplier) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 400 ? 2 : (screenWidth < 600 ? 2 : 4);
    final aspectRatio = screenWidth < 400 ? 1.2 : 0.9;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: aspectRatio,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return TweenAnimationBuilder<double>(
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
          child: GlassCard(
            padding: EdgeInsets.all(12 * paddingMultiplier),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  stat.icon,
                  color: stat.color,
                  size: 20 * paddingMultiplier,
                ),
                SizedBox(height: 8 * paddingMultiplier),
                Text(
                  '${stat.value}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18 * paddingMultiplier,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4 * paddingMultiplier),
                Text(
                  stat.label,
                  style: TextStyle(
                    color: const Color(0xFF8A8A9E),
                    fontSize: 10 * paddingMultiplier,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityProgress(double paddingMultiplier) {
    return GlassCard(
      padding: EdgeInsets.all(24 * paddingMultiplier),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: const Color(0xFF00F0FF),
                size: 20 * paddingMultiplier,
              ),
              const SizedBox(width: 8),
              Text(
                'Ваш прогресс',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16 * paddingMultiplier,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '342 / 500',
                style: TextStyle(
                  color: const Color(0xFF00F0FF),
                  fontSize: 14 * paddingMultiplier,
                ),
              ),
            ],
          ),
          SizedBox(height: 16 * paddingMultiplier),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              AnimatedBuilder(
                animation: _progressAnimationController,
                builder: (context, child) {
                  return FractionallySizedBox(
                    widthFactor: 0.68 * _progressAnimationController.value,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 12 * paddingMultiplier),
          Text(
            'Еще 158 запросов до уровня «Эксперт» 🎯',
            style: TextStyle(
              color: const Color(0xFFB0B0C0),
              fontSize: 14 * paddingMultiplier,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(double paddingMultiplier) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 600 ? 2 : 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Достижения',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18 * paddingMultiplier,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 16 * paddingMultiplier),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 500 + (index * 100)),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: value,
                    child: child,
                  ),
                );
              },
              child: GlassCard(
                padding: EdgeInsets.all(16 * paddingMultiplier),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40 * paddingMultiplier,
                      height: 40 * paddingMultiplier,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: achievement.unlocked
                            ? const LinearGradient(
                          colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                        )
                            : null,
                        color: achievement.unlocked ? null : const Color(0xFF1A1A2E),
                        border: achievement.unlocked
                            ? null
                            : Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.emoji_events,
                          color: achievement.unlocked ? Colors.white : const Color(0xFF8A8A9E),
                          size: 20 * paddingMultiplier,
                        ),
                      ),
                    ),
                    SizedBox(height: 8 * paddingMultiplier),
                    Text(
                      achievement.title,
                      style: TextStyle(
                        color: achievement.unlocked ? Colors.white : const Color(0xFF8A8A9E),
                        fontSize: 14 * paddingMultiplier,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4 * paddingMultiplier),
                    Text(
                      achievement.description,
                      style: TextStyle(
                        color: const Color(0xFF8A8A9E),
                        fontSize: 10 * paddingMultiplier,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickSettings(double paddingMultiplier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Быстрые настройки',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18 * paddingMultiplier,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextButton(
              onPressed: _navigateToSettings,
              child: Text(
                'Все настройки',
                style: TextStyle(
                  color: const Color(0xFF00F0FF),
                  fontSize: 14 * paddingMultiplier,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8 * paddingMultiplier),

        GlassCard(
          padding: EdgeInsets.all(8 * paddingMultiplier),
          child: Accordion(
            items: [
              AccordionItem(
                icon: Icons.notifications,
                iconColor: const Color(0xFF00F0FF),
                title: const Text('Уведомления'),
                content: const Text('Включены • Получать все уведомления'),
              ),
              AccordionItem(
                icon: Icons.dark_mode,
                iconColor: const Color(0xFFAA00FF),
                title: const Text('Темная тема'),
                content: const Text('Включена • Автоматически'),
              ),
              AccordionItem(
                icon: Icons.volume_up,
                iconColor: const Color(0xFFFF1A6B),
                title: const Text('Звук'),
                content: const Text('Включен • Уровень 70%'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(double paddingMultiplier) {
    return NeoButton(
      onPressed: () {
        AlertDialogUtils.showConfirm(
          context: context,
          title: 'Выход из аккаунта',
          description: 'Вы уверены, что хотите выйти?',
          confirmText: 'Выйти',
          onConfirm: _logout,
        );
      },
      variant: NeoButtonVariant.outline,
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout, size: 18 * paddingMultiplier),
          SizedBox(width: 8 * paddingMultiplier),
          const Text('Выйти из аккаунта'),
        ],
      ),
    );
  }

  // 👇 ДОБАВЛЯЕМ НЕДОСТАЮЩИЙ МЕТОД _buildFooter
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

class StatItem {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class Achievement {
  final String title;
  final String description;
  final bool unlocked;

  Achievement({
    required this.title,
    required this.description,
    required this.unlocked,
  });
}