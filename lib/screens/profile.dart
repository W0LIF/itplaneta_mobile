import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui' show ImageFilter;
import 'package:provider/provider.dart';  // ✅ Добавить импорт
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../components/bottom_nav.dart';
import '../router.dart';
import '../theme/app_colors.dart';
import '../providers/auth_provider.dart';  // ✅ Добавить импорт

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> with TickerProviderStateMixin {
  String selectedCity = 'Самара';
  final List<String> cities = ['Москва', 'Санкт-Петербург', 'Самара'];

  late final List<Map<String, dynamic>> _statItems = [
    {
      'label': 'Запросов',
      'key': 'query_count',
      'icon': Icons.calendar_today,
      'color': (bool isDark) => isDark ? const Color(0xFF00F0FF) : const Color(0xFF0088DD)
    },
    {
      'label': 'Дней подряд',
      'key': 'streak_days',
      'icon': Icons.emoji_events,
      'color': (bool isDark) => isDark ? const Color(0xFFFF1A6B) : const Color(0xFFDD1155)
    },
    {
      'label': 'Достижений',
      'key': 'achievements_count',
      'icon': Icons.star,
      'color': (bool isDark) => isDark ? const Color(0xFFAA00FF) : const Color(0xFF8800DD)
    },
    {
      'label': 'Задач',
      'key': 'tasks_completed',
      'icon': Icons.check,
      'color': (bool isDark) => const Color(0xFF00E676)
    },
  ];

  final List<Map<String, dynamic>> achievements = [
    {'title': 'Новичок', 'description': 'Первый запрос', 'icon': Icons.emoji_events, 'requirement': 1},
    {'title': 'Горожанин', 'description': '100 запросов', 'icon': Icons.location_city, 'requirement': 100},
    {'title': 'Эксперт', 'description': '500 запросов', 'icon': Icons.school, 'requirement': 500},
    {'title': 'Помощник', 'description': 'Помог 10 друзьям', 'icon': Icons.people, 'requirement': 10},
  ];

  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;
  late final AnimationController _progressAnimation;
  late final List<AnimationController> _hoverControllers;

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

    _progressAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _hoverControllers = List.generate(20, (index) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    ));
  }

  @override
  void dispose() {
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    _progressAnimation.dispose();
    for (var controller in _hoverControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _navigateToSettings() {
    Navigator.pushNamed(context, AppRouter.settings);
  }

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRouter.login);
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Выход из аккаунта',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.cosmicBlack,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Вы уверены, что хотите выйти?',
            style: TextStyle(
              color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Отмена',
                style: TextStyle(
                  color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _logout();
              },
              child: const Text(
                'Выйти',
                style: TextStyle(
                  color: Color(0xFFFF1A6B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvatar(bool isDark, String? avatarUrl, String? name) {
    return AspectRatio(
      aspectRatio: 1 / 1,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: avatarUrl == null
              ? LinearGradient(
            colors: isDark
                ? [AppColors.electricCyan, AppColors.vibrantPurple]
                : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
          )
              : null,
        ),
        child: avatarUrl != null
            ? ClipOval(
          child: Image.network(
            avatarUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 48,
                ),
              );
            },
          ),
        )
            : Center(
          child: Text(
            name?.isNotEmpty == true ? name![0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final stats = authProvider.stats;

    // Если пользователь не загружен, показываем загрузку
    if (user == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          _buildAnimatedBackground(isDark),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildHeader(isDark),
                  const SizedBox(height: 24),
                  _buildProfileCard(isDark, user),
                  const SizedBox(height: 24),
                  _buildStatsGrid(isDark, stats),
                  const SizedBox(height: 24),
                  _buildActivityProgress(isDark, stats),
                  const SizedBox(height: 24),
                  _buildAchievements(isDark, stats),
                  const SizedBox(height: 24),
                  _buildLogoutButton(isDark),
                  const SizedBox(height: 16),
                  _buildFooter(isDark),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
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
          animation: _bgAnimation1,
          builder: (context, child) {
            return Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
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
          animation: _bgAnimation2,
          builder: (context, child) {
            return Positioned(
              bottom: MediaQuery.of(context).size.height * 0.1,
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

  Widget _buildHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : AppColors.cosmicBlack).withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                size: 24,
              ),
            ),
          ),
        ),
        Text(
          'Личный кабинет',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.cosmicBlack,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _navigateToSettings,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : AppColors.cosmicBlack).withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.settings,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(bool isDark, user) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              children: [
                _buildAvatar(isDark, user.avatarUrl, user.name),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        // TODO: реализовать загрузку фото
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.vibrantPurple : const Color(0xFF8800DD),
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
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name ?? 'Пользователь',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                    fontSize: 14,
                  ),
                ),
                if (user.phone != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.phone!,
                    style: TextStyle(
                      color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: (isDark ? Colors.white : AppColors.cosmicBlack).withValues(alpha: 0.1),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      DropdownButton<String>(
                        value: selectedCity,
                        dropdownColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                        underline: const SizedBox(),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: isDark ? Colors.white : AppColors.cosmicBlack,
                          size: 18,
                        ),
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.cosmicBlack,
                          fontSize: 14,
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
                const SizedBox(height: 12),

                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'На платформе с ${_formatDate(user.createdAt)}',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  Widget _buildStatsGrid(bool isDark, Map<String, dynamic> stats) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: _statItems.length,
      itemBuilder: (context, index) {
        final stat = _statItems[index];
        final value = stats[stat['key']] ?? 0;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 500 + (index * 100)),
          curve: Curves.easeOut,
          builder: (context, animValue, child) {
            return Opacity(
              opacity: animValue,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - animValue)),
                child: child,
              ),
            );
          },
          child: MouseRegion(
            onEnter: (_) => _hoverControllers[index].forward(),
            onExit: (_) => _hoverControllers[index].reverse(),
            child: AnimatedBuilder(
              animation: _hoverControllers[index],
              builder: (context, child) {
                return Transform.scale(
                  scale: 1 + _hoverControllers[index].value * 0.05,
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          stat['icon'],
                          color: stat['color'](isDark),
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$value',
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.cosmicBlack,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stat['label'],
                          style: TextStyle(
                            color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                            fontSize: 11,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityProgress(bool isDark, Map<String, dynamic> stats) {
    final queryCount = stats['query_count'] ?? 0;
    final nextLevel = 500; // Цель для уровня "Эксперт"
    final progress = queryCount / nextLevel;
    final remaining = nextLevel - queryCount;

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Ваш прогресс',
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '$queryCount / $nextLevel',
                style: TextStyle(
                  color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A2E) : const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return FractionallySizedBox(
                    widthFactor: progress * _progressAnimation.value,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [AppColors.electricCyan, AppColors.vibrantPurple]
                              : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            remaining > 0
                ? 'Еще $remaining запросов до уровня «Эксперт» 🎯'
                : 'Поздравляем! Вы достигли уровня «Эксперт»! 🏆',
            style: TextStyle(
              color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(bool isDark, Map<String, dynamic> stats) {
    final queryCount = stats['query_count'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Достижения',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.cosmicBlack,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            final isUnlocked = queryCount >= achievement['requirement'];
            final controllerIndex = _statItems.length + index;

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
              child: MouseRegion(
                onEnter: (_) => _hoverControllers[controllerIndex].forward(),
                onExit: (_) => _hoverControllers[controllerIndex].reverse(),
                child: AnimatedBuilder(
                  animation: _hoverControllers[controllerIndex],
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1 + _hoverControllers[controllerIndex].value * 0.05,
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isUnlocked
                                    ? LinearGradient(
                                  colors: isDark
                                      ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                      : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                                )
                                    : null,
                                color: isUnlocked
                                    ? null
                                    : (isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100),
                                border: isUnlocked
                                    ? null
                                    : Border.all(
                                  color: (isDark ? Colors.white : AppColors.cosmicBlack).withValues(alpha: 0.1),
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  achievement['icon'],
                                  color: isUnlocked
                                      ? Colors.white
                                      : (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E)),
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              achievement['title'] as String,
                              style: TextStyle(
                                color: isUnlocked
                                    ? (isDark ? Colors.white : AppColors.cosmicBlack)
                                    : (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E)),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              achievement['description'] as String,
                              style: TextStyle(
                                color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                fontSize: 11,
                              ),
                            ),
                            if (!isUnlocked) ...[
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: queryCount / achievement['requirement'],
                                backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$queryCount / ${achievement['requirement']}',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLogoutButton(bool isDark) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: NeoButton(
        onPressed: _showLogoutDialog,
        variant: NeoButtonVariant.outline,
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, size: 18),
            const SizedBox(width: 8),
            const Text('Выйти из аккаунта'),
          ],
        ),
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