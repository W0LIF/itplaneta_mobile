import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../components/glass_card.dart';
import '../router.dart';
import '../models/quick_action.dart';
import '../theme/app_colors.dart';

class MainHub extends StatefulWidget {
  const MainHub({super.key});

  @override
  State<MainHub> createState() => _MainHubState();
}

class _MainHubState extends State<MainHub> with TickerProviderStateMixin {
  bool _isListening = false;
  final String _city = 'Самара, Октябрьский';

  // Состояния для наведения на каждый элемент
  final List<bool> _isHovered = [];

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
    ),
    QuickAction(
      icon: Icons.business,
      label: 'МФЦ',
      startColor: const Color(0xFF1A1A2E),
      endColor: const Color(0xFF2A2A3E),
    ),
    QuickAction(
      icon: Icons.warning,
      label: 'Штрафы',
      startColor: const Color(0xFFFF1A6B),
      endColor: const Color(0xFFAA0044),
      hasAlert: true,
    ),
    QuickAction(
      icon: Icons.home,
      label: 'ЖКХ',
      startColor: const Color(0xFF1A1A2E),
      endColor: const Color(0xFF2A2A3E),
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Инициализируем список состояний наведения
    _isHovered.addAll(List.generate(_quickActions.length, (index) => false));

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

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
      setState(() {
        _isListening = false;
      });
      Navigator.pushNamed(context, AppRouter.chat);
    });
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, AppRouter.profile);
  }

  void _navigateToNotifications() {
    Navigator.pushNamed(context, AppRouter.notifications);
  }

  void _openMenu() {
    // Открываем боковое меню или показываем bottomsheet
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildMenuSheet(),
    );
  }

  Widget _buildMenuSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Индикатор (полоска сверху)
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Заголовок
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Меню',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Divider(color: Color(0xFF2A2A3C)),

            // Пункты меню
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Личный кабинет',
              subtitle: 'Ваш профиль и статистика',
              onTap: () {
                Navigator.pop(context);
                _navigateToProfile();
              },
            ),

            _buildMenuItem(
              icon: Icons.notifications_none,
              title: 'Уведомления',
              subtitle: 'Последние события',
              onTap: () {
                Navigator.pop(context);
                _navigateToNotifications();
              },
            ),

            _buildMenuItem(
              icon: Icons.settings_outlined,
              title: 'Настройки',
              subtitle: 'Настройки приложения',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRouter.settings);
              },
            ),

            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Помощь',
              subtitle: 'FAQ и поддержка',
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to help screen
              },
            ),

            const Divider(color: Color(0xFF2A2A3C)),

            _buildMenuItem(
              icon: Icons.logout,
              title: 'Выйти',
              subtitle: 'Выход из аккаунта',
              iconColor: const Color(0xFFFF1A6B),
              textColor: const Color(0xFFFF1A6B),
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog();
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Color iconColor = Colors.white,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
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
        style: const TextStyle(
          color: Color(0xFF8A8A9E),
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
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        title: const Text(
          'Выход из аккаунта',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Вы уверены, что хотите выйти?',
          style: TextStyle(color: Color(0xFFB0B0C0)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Отмена',
              style: TextStyle(color: Color(0xFF8A8A9E)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Закрыть диалог
              Navigator.pushReplacementNamed(context, AppRouter.login);
            },
            child: const Text(
              'Выйти',
              style: TextStyle(color: Color(0xFFFF1A6B)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cosmicBlack,
      body: SafeArea(
        child: Stack(
          children: [
            // Animated background
            _buildAnimatedBackground(),

            // Main content
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Top Navigation
                  _buildTopNavigation(),

                  const SizedBox(height: 24),

                  // Weather Widget
                  _buildWeatherWidget(),

                  const SizedBox(height: 24),

                  // Quick Actions
                  _buildQuickActions(),

                  const SizedBox(height: 24),

                  // Voice Input
                  _buildVoiceInput(),

                  const SizedBox(height: 24),

                  // Context Widgets
                  _buildContextWidgets(),

                  const SizedBox(height: 24),

                  // Event Feed
                  _buildEventFeed(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_bgAnimation1, _bgAnimation2]),
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.electricCyan.withOpacity(0.1 * (0.8 + 0.2 * _bgAnimation1.value)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.vibrantPurple.withOpacity(0.1 * (0.8 + 0.2 * _bgAnimation2.value)),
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

  Widget _buildTopNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Menu button (три полоски) - 👈 ИСПРАВЛЕНО!
        IconButton(
          onPressed: _openMenu,  // 👈 Теперь открывает меню
          icon: const Icon(Icons.menu, color: AppColors.white),
        ),

        // City selector
        Flexible(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.location_on, color: AppColors.electricCyan, size: 20),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    _city,
                    style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, color: AppColors.microText, size: 20),
              ],
            ),
          ),
        ),

        // Notification and profile
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                IconButton(
                  onPressed: _navigateToNotifications,
                  icon: const Icon(Icons.notifications_none, color: AppColors.white),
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

            IconButton(
              onPressed: _navigateToProfile,
              icon: const Icon(Icons.person_outline, color: AppColors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeatherWidget() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny, color: AppColors.electricCyan, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Wrap(
              spacing: 16.0,
              runSpacing: 8.0,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  '+3°C',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Закат 18:42',
                  style: TextStyle(color: AppColors.lightGray),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Завтра снег', style: TextStyle(color: AppColors.white)),
                    SizedBox(width: 4),
                    Icon(Icons.cloud, color: AppColors.white, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _quickActions.length,
        itemBuilder: (context, index) {
          final action = _quickActions[index];
          return _buildQuickActionItem(action, index);
        },
      ),
    );
  }

  Widget _buildQuickActionItem(QuickAction action, int index) {
    // Для веб-версии (MouseRegion)
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            switch (action.label) {
              case 'Парковка':
                Navigator.pushNamed(context, AppRouter.map);
                break;
              case 'МФЦ':
                Navigator.pushNamed(context, AppRouter.map);
                break;
              case 'Штрафы':
              // TODO: Navigate to fines screen
                break;
              case 'ЖКХ':
                Navigator.pushNamed(context, AppRouter.tasks);
                break;
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [action.startColor, action.endColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: action.startColor.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 0,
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
                    if (action.hasAlert)
                      const Positioned(
                        top: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Color(0xFFFF1A6B),
                          child: CircleAvatar(
                            radius: 6,
                            backgroundColor: Color(0xFF0C0C1C),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  action.label,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVoiceInput() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Stack(
        children: [
          if (_isListening)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: child,
                );
              },
            ),
          Row(
            children: [
              const Icon(Icons.search, color: AppColors.microText, size: 20),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRouter.chat),
                  child: const Text(
                    'Спроси о городе... например "Как записать ребенка в школу?"',
                    style: TextStyle(
                      color: AppColors.microText,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _handleVoiceInput,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.electricCyan, Color(0xFF0088AA)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: _isListening
                        ? [
                      BoxShadow(
                        color: AppColors.electricCyan.withOpacity(0.7),
                        blurRadius: 20,
                        spreadRadius: 0,
                      ),
                    ]
                        : null,
                  ),
                  child: const Center(
                    child: Icon(Icons.mic, color: AppColors.cosmicBlack, size: 32),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContextWidgets() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 600;

        if (isNarrow) {
          return Column(
            children: [
              _buildParkingWidget(),
              const SizedBox(height: 16),
              _buildMfcWidget(),
            ],
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildParkingWidget(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMfcWidget(),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildParkingWidget() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      onTap: () => Navigator.pushNamed(context, AppRouter.tasks),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_parking, color: AppColors.electricCyan, size: 24),
              const SizedBox(width: 8),
              const Text('Парковка сейчас', style: TextStyle(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Ленинградская',
            style: TextStyle(color: AppColors.lightGray, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            'Свободно: 12 мест',
            style: TextStyle(color: AppColors.emerald, fontSize: 14),
          ),
          const Text(
            'Тариф: 40₽/час',
            style: TextStyle(color: AppColors.microText, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: AppColors.cosmicBlack,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('🚗 ПРОДЛИТЬ'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMfcWidget() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      onTap: () => Navigator.pushNamed(context, AppRouter.map),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.business, color: AppColors.electricCyan, size: 24),
              const SizedBox(width: 8),
              const Text('Ближайшее МФЦ', style: TextStyle(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'МФЦ Октябрьский',
            style: TextStyle(color: AppColors.lightGray, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            'Очередь: 2 человека',
            style: TextStyle(color: AppColors.emerald, fontSize: 14),
          ),
          const Text(
            'До закрытия: 3ч',
            style: TextStyle(color: AppColors.microText, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.white),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: AppColors.white,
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

  Widget _buildEventFeed() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Важные события',
          style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        _buildEventItem(
          title: 'Отключение воды',
          description: 'Завтра с 10:00 до 18:00',
          location: 'ул. Ново-Садовая, 16',
          color: const Color(0xFFFF1A6B),
        ),
        const SizedBox(height: 8),
        _buildEventItem(
          title: 'Пробка на Ново-Садовой',
          description: '7 баллов. Объезд через Московское шоссе?',
          color: const Color(0xFFAA00FF),
        ),
        const SizedBox(height: 8),
        _buildEventItem(
          title: 'Драмтеатр «Гроза»',
          description: 'Сегодня, осталось 12 билетов',
          color: const Color(0xFF00F0FF),
        ),
      ],
    );
  }

  Widget _buildEventItem({
    required String title,
    required String description,
    String? location,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: AppColors.lightGray, fontSize: 14),
                ),
                if (location != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    location,
                    style: const TextStyle(color: AppColors.microText, fontSize: 12),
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