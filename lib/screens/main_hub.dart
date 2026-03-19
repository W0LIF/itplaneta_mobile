import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import '../components/glass_card.dart';
import '../router.dart';
import '../models/quick_action.dart';
import '../theme/app_colors.dart';
import '../components/bottom_nav.dart';
import '../providers/auth_provider.dart';

class MainHub extends StatefulWidget {
  const MainHub({super.key});

  @override
  State<MainHub> createState() => _MainHubState();
}

class _MainHubState extends State<MainHub> with TickerProviderStateMixin {
  bool _isListening = false;
  final String _city = 'Самара, Октябрьский';

  late final AnimationController _pulseController;
  late final AnimationController _bgAnimation1;
  late final AnimationController _bgAnimation2;

  final List<QuickAction> _quickActions = [
    QuickAction(
      icon: Icons.local_parking,
      label: 'Парковка',
      startColor: const Color(0xFF00F0FF),
      endColor: const Color(0xFF0088AA),
      isActive: true,
      route: AppRouter.map,
    ),
    QuickAction(
      icon: Icons.business,
      label: 'МФЦ',
      startColor: const Color(0xFF1A1A2E),
      endColor: const Color(0xFF2A2A3E),
      route: AppRouter.map,
    ),
    QuickAction(
      icon: Icons.movie,
      label: 'Развлечения',
      startColor: const Color(0xFFAA00FF),
      endColor: const Color(0xFF6600AA),
      route: AppRouter.entertainment,
    ),
    QuickAction(
      icon: Icons.work,
      label: 'Работа',
      startColor: const Color(0xFF00E676),
      endColor: const Color(0xFF00AA55),
      route: AppRouter.work,
    ),
    QuickAction(
      icon: Icons.home,
      label: 'ЖКХ',
      startColor: const Color(0xFF1A1A2E),
      endColor: const Color(0xFF2A2A3E),
      route: AppRouter.tasks,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _bgAnimation1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _bgAnimation2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bgAnimation1.dispose();
    _bgAnimation2.dispose();
    super.dispose();
  }

  void _handleVoiceInput() {
    setState(() {
      _isListening = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isListening = false;
        });
        Navigator.pushNamed(context, AppRouter.chat);
      }
    });
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, AppRouter.profile);
  }

  void _navigateToNotifications() {
    Navigator.pushNamed(context, AppRouter.notifications);
  }

  void _openMenu() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildMenuSheet(authProvider),
    );
  }


  Widget _buildMenuSheet(AuthProvider authProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = authProvider.user;
    final stats = authProvider.stats;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(  // ✅ Добавлено!
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.black).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              if (user != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            user.name?.isNotEmpty == true ? user.name![0].toUpperCase() : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name ?? 'Пользователь',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              user.email,
                              style: TextStyle(
                                color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: isDark ? const Color(0xFF2A2A3C) : const Color(0xFFE0E0E0)),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMenuStat(
                        value: '${stats['query_count'] ?? 0}',
                        label: 'Запросов',
                        isDark: isDark,
                      ),
                      _buildMenuStat(
                        value: '${stats['streak_days'] ?? 0}',
                        label: 'Дней',
                        isDark: isDark,
                      ),
                      _buildMenuStat(
                        value: '${stats['achievements_count'] ?? 0}',
                        label: 'Наград',
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                Divider(color: isDark ? const Color(0xFF2A2A3C) : const Color(0xFFE0E0E0)),
              ],

              _buildMenuItem(
                icon: Icons.person_outline,
                title: 'Личный кабинет',
                subtitle: 'Ваш профиль и статистика',
                iconColor: isDark ? Colors.white : AppColors.cosmicBlack,
                textColor: isDark ? Colors.white : AppColors.cosmicBlack,
                onTap: () {
                  Navigator.pop(context);
                  _navigateToProfile();
                },
              ),
              _buildMenuItem(
                icon: Icons.notifications_none,
                title: 'Уведомления',
                subtitle: 'Последние события',
                iconColor: isDark ? Colors.white : AppColors.cosmicBlack,
                textColor: isDark ? Colors.white : AppColors.cosmicBlack,
                onTap: () {
                  Navigator.pop(context);
                  _navigateToNotifications();
                },
              ),
              _buildMenuItem(
                icon: Icons.celebration,
                title: 'Развлечения',
                subtitle: 'Кино, театр, концерты',
                iconColor: const Color(0xFFAA00FF),
                textColor: isDark ? Colors.white : AppColors.cosmicBlack,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRouter.entertainment);
                },
              ),
              _buildMenuItem(
                icon: Icons.work,
                title: 'Работа',
                subtitle: 'Вакансии и резюме',
                iconColor: const Color(0xFF00E676),
                textColor: isDark ? Colors.white : AppColors.cosmicBlack,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRouter.work);
                },
              ),
              _buildMenuItem(
                icon: Icons.settings_outlined,
                title: 'Настройки',
                subtitle: 'Настройки приложения',
                iconColor: isDark ? Colors.white : AppColors.cosmicBlack,
                textColor: isDark ? Colors.white : AppColors.cosmicBlack,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRouter.settings);
                },
              ),

              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF1A6B).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Color(0xFFFF1A6B),
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Выйти',
                  style: TextStyle(
                    color: Color(0xFFFF1A6B),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFFF1A6B),
                  size: 16,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog();
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildMenuStat({
    required String value,
    required String label,
    required bool isDark,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
        subtitle,
        style: TextStyle(
          color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
          fontSize: 14,
        ),
      )
          : null,
      onTap: onTap,
    );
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

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final stats = authProvider.stats;

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Stack(
          children: [
            _buildAnimatedBackground(isDark),

            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: isSmallScreen ? 16 : 24,
                    right: isSmallScreen ? 16 : 24,
                    bottom: 80,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 80,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          _buildTopNavigation(isDark, user, stats),
                          const SizedBox(height: 24),
                          _buildWeatherWidget(isDark),
                          const SizedBox(height: 24),

                          // ✅ Фиксированная высота для быстрых действий
                          SizedBox(
                            height: 120,
                            child: _buildQuickActions(isDark),
                          ),

                          const SizedBox(height: 24),
                          _buildVoiceInput(isDark),
                          const SizedBox(height: 24),

                          // ✅ Убираем лишние отступы внутри _buildContextWidgets
                          _buildContextWidgets(isDark),

                          const SizedBox(height: 24),

                          // ✅ Ограничиваем высоту событий
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxHeight: 200,
                            ),
                            child: _buildEventFeed(isDark),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
  Widget _buildAnimatedBackground(bool isDark) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bgAnimation1, _bgAnimation2]),
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -100,
              right: -100,
              child: Transform.scale(
                scale: 0.8 + (0.4 * _bgAnimation1.value),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isDark ? AppColors.electricCyan : const Color(0xFF0088DD))
                            .withOpacity(0.1 * (0.7 + 0.3 * _bgAnimation1.value)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -100,
              child: Transform.scale(
                scale: 1.0 + (0.4 * _bgAnimation2.value),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isDark ? AppColors.vibrantPurple : const Color(0xFF8800DD))
                            .withOpacity(0.1 * (0.7 + 0.3 * _bgAnimation2.value)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopNavigation(bool isDark, user, Map<String, dynamic> stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _openMenu,
          icon: Icon(Icons.menu, color: isDark ? AppColors.white : AppColors.cosmicBlack),
        ),

        Flexible(
          child: TextButton.icon(
            onPressed: () {},
            icon: Icon(
              Icons.location_on,
              color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
              size: 20,
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    _city,
                    style: TextStyle(
                      color: isDark ? AppColors.white : AppColors.cosmicBlack,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                IconButton(
                  onPressed: _navigateToNotifications,
                  icon: Icon(
                    Icons.notifications_none,
                    color: isDark ? AppColors.white : AppColors.cosmicBlack,
                  ),
                ),
                const Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: Color(0xFFFF1A6B),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: _navigateToProfile,
              child: Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(left: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [AppColors.electricCyan, AppColors.vibrantPurple]
                        : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    user?.name?.isNotEmpty == true ? user.name![0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeatherWidget(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wb_sunny,
            color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
            size: 32,
          ),
          const SizedBox(width: 8),
          Text(
            '+3°C',
            style: TextStyle(
              color: isDark ? AppColors.white : AppColors.cosmicBlack,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 24,
            color: isDark ? const Color(0xFF2A2A3C) : const Color(0xFFE0E0E0),
          ),
          const SizedBox(width: 16),
          Text(
            'Закат 18:42',
            style: TextStyle(
              color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 24,
            color: isDark ? const Color(0xFF2A2A3C) : const Color(0xFFE0E0E0),
          ),
          const SizedBox(width: 16),
          Row(
            children: [
              Text(
                'Завтра снег',
                style: TextStyle(
                  color: isDark ? AppColors.white : AppColors.cosmicBlack,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.cloud,
                color: isDark ? AppColors.white : AppColors.cosmicBlack,
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(bool isDark) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: _quickActions.length,
      itemBuilder: (context, index) {
        final action = _quickActions[index];
        return _buildQuickActionItem(action, index, isDark);
      },
    );
  }

  Widget _buildQuickActionItem(QuickAction action, int index, bool isDark) {
    return GestureDetector(
      onTap: () {
        if (action.route != null) {
          Navigator.pushNamed(context, action.route!);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [action.startColor, action.endColor],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: action.startColor.withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  action.icon,
                  color: AppColors.white,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: TextStyle(
                color: isDark ? AppColors.white : AppColors.cosmicBlack,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceInput(bool isDark) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRouter.chat),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [AppColors.electricCyan, AppColors.vibrantPurple]
                            : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.auto_awesome, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'AI Помощник',
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.cosmicBlack,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.electricCyan : const Color(0xFF0088DD))
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Онлайн',
                                style: TextStyle(
                                  color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0C0C1C).withOpacity(0.5) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark ? null : Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Спроси о городе... например "Как записать ребенка в школу?"',
                        style: TextStyle(
                          color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _handleVoiceInput,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [AppColors.electricCyan, const Color(0xFF0088AA)]
                                : [const Color(0xFF0088DD), const Color(0xFF0066AA)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: _isListening
                              ? [
                            BoxShadow(
                              color: (isDark ? AppColors.electricCyan : const Color(0xFF0088DD))
                                  .withOpacity(0.7),
                              blurRadius: 20,
                            ),
                          ]
                              : null,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.mic,
                            color: isDark ? AppColors.cosmicBlack : Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildChip('💡 Документы', isDark),
                  _buildChip('🚗 Транспорт', isDark),
                  _buildChip('🏢 Услуги', isDark),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildContextWidgets(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildParkingWidget(isDark),
        const SizedBox(height: 16),
        _buildMfcWidget(isDark),
      ],
    );
  }

  Widget _buildParkingWidget(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_parking,
                color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Парковка сейчас',
                style: TextStyle(
                  color: isDark ? AppColors.white : AppColors.cosmicBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Ленинградская',
            style: TextStyle(
              color: isDark ? AppColors.lightGray : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Свободно: ',
                style: TextStyle(
                  color: isDark ? AppColors.lightGray : const Color(0xFF5A5A6E),
                  fontSize: 14,
                ),
              ),
              Text(
                '12 мест',
                style: TextStyle(
                  color: isDark ? AppColors.emerald : const Color(0xFF00AA88),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            'Тариф: 40₽/час',
            style: TextStyle(
              color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRouter.tasks),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.visibility,
                    size: 16,
                    color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                  ),
                  const SizedBox(width: 4),
                  const Text('ПРОСМОТРЕТЬ'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMfcWidget(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.business,
                color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Ближайшее МФЦ',
                style: TextStyle(
                  color: isDark ? AppColors.white : AppColors.cosmicBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'МФЦ Октябрьский',
            style: TextStyle(
              color: isDark ? AppColors.lightGray : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Очередь: ',
                style: TextStyle(
                  color: isDark ? AppColors.lightGray : const Color(0xFF5A5A6E),
                  fontSize: 14,
                ),
              ),
              Text(
                '2 человека',
                style: TextStyle(
                  color: isDark ? AppColors.emerald : const Color(0xFF00AA88),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            'До закрытия: 3ч',
            style: TextStyle(
              color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRouter.map),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? Colors.white : AppColors.cosmicBlack,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.navigation, size: 16),
                  SizedBox(width: 4),
                  Text('МАРШРУТ'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventFeed(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Важные события',
            style: TextStyle(
              color: isDark ? AppColors.white : AppColors.cosmicBlack,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildEventItem(
          title: 'Отключение воды',
          description: 'Завтра с 10:00 до 18:00',
          location: 'ул. Ново-Садовая, 16',
          color: const Color(0xFFFF1A6B),
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _buildEventItem(
          title: 'Пробка на Ново-Садовой',
          description: '7 баллов. Объезд через Московское шоссе?',
          color: const Color(0xFFAA00FF),
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRouter.entertainment),
          child: _buildEventItem(
            title: 'Драмтеатр «Гроза»',
            description: 'Сегодня, осталось 12 билетов',
            color: const Color(0xFF00F0FF),
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildEventItem({
    required String title,
    required String description,
    String? location,
    required Color color,
    required bool isDark,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDark ? AppColors.white : AppColors.cosmicBlack,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                    fontSize: 13,
                  ),
                ),
                if (location != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    location,
                    style: const TextStyle(
                      color: Color(0xFF8A8A9E),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}