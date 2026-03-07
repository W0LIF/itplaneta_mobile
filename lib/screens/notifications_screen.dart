import 'package:flutter/material.dart';
import '../components/glass_card.dart';
import '../components/bottom_nav.dart';
import '../router.dart';
import 'dart:ui' show ImageFilter;

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  NotificationFilter _filter = NotificationFilter.all;
  late final AnimationController _bgAnimation;

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      type: NotificationType.alert,
      title: 'Просроченный штраф',
      message: 'Оплата парковки за март просрочена на 3 дня. Штраф: 500₽ + долг 1200₽',
      time: '5 мин назад',
      read: false,
      city: 'Самара',
      action: NotificationAction(label: 'Оплатить'),
    ),
    NotificationItem(
      id: '2',
      type: NotificationType.success,
      title: 'Замена прав завершена',
      message: 'Ваше новое водительское удостоверение готово к выдаче в МФЦ Октябрьский',
      time: '2 часа назад',
      read: false,
      city: 'Самара',
      action: NotificationAction(label: 'Посмотреть'),
    ),
    NotificationItem(
      id: '3',
      type: NotificationType.event,
      title: 'Разводные мосты',
      message: 'Сегодня в 01:30 разводка Дворцового моста. Планируйте маршрут заранее',
      time: '3 часа назад',
      read: true,
      city: 'Санкт-Петербург',
    ),
    NotificationItem(
      id: '4',
      type: NotificationType.document,
      title: 'Готовность паспорта',
      message: 'Паспорт готов к выдаче. Вы можете забрать его в МФЦ в рабочие часы',
      time: 'Вчера',
      read: true,
      city: 'Москва',
    ),
    NotificationItem(
      id: '5',
      type: NotificationType.location,
      title: 'Новая парковка рядом',
      message: 'Открылась новая платная парковка на Московском шоссе, 5 мин от вас',
      time: 'Вчера',
      read: true,
      city: 'Самара',
    ),
    NotificationItem(
      id: '6',
      type: NotificationType.payment,
      title: 'Передать показания счетчиков',
      message: 'Напоминание: до 25 февраля нужно передать показания счетчиков воды и электричества',
      time: '2 дня назад',
      read: true,
      city: 'Самара',
      action: NotificationAction(label: 'Передать'),
    ),
    NotificationItem(
      id: '7',
      type: NotificationType.success,
      title: 'Пополнение транспортной карты',
      message: 'Баланс Тройки пополнен на 1000₽. Текущий баланс: 1450₽',
      time: '3 дня назад',
      read: true,
      city: 'Москва',
    ),
    NotificationItem(
      id: '8',
      type: NotificationType.event,
      title: 'Пробки в центре',
      message: 'Сильные пробки на Садовом кольце из-за ДТП. Рекомендуем использовать метро',
      time: '1 неделю назад',
      read: true,
      city: 'Москва',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgAnimation.dispose();
    super.dispose();
  }

  int get _unreadCount => _notifications.where((n) => !n.read).length;

  List<NotificationItem> get _filteredNotifications {
    switch (_filter) {
      case NotificationFilter.unread:
        return _notifications.where((n) => !n.read).toList();
      case NotificationFilter.read:
        return _notifications.where((n) => n.read).toList();
      default:
        return _notifications;
    }
  }

  void _markAsRead(String id) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(read: true);
      }
    });
  }

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(read: true);
      }
    });
  }

  void _clearAll() {
    setState(() {
      _notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C1C),
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildFilters(),
                Expanded(
                  child: _notifications.isEmpty
                      ? _buildEmptyState()
                      : _buildNotificationsList(),
                ),
                if (_notifications.isNotEmpty) _buildClearAllButton(),
              ],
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
    return AnimatedBuilder(
      animation: _bgAnimation,
      builder: (context, child) {
        return Positioned(
          top: MediaQuery.of(context).size.height * 0.05,
          right: -100,
          child: Transform.scale(
            scale: 1 + _bgAnimation.value * 0.2,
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
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: const Color(0xFF1A1A2E).withOpacity(0.8),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A3C),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Уведомления',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (_unreadCount > 0)
                      GestureDetector(
                        onTap: _markAllAsRead,
                        child: Text(
                          'Все прочитано',
                          style: TextStyle(
                            color: const Color(0xFF00F0FF),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 80),
                  ],
                ),
                if (_unreadCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '$_unreadCount непрочитанных',
                      style: const TextStyle(
                        color: Color(0xFF00F0FF),
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Все (${_notifications.length})',
            isSelected: _filter == NotificationFilter.all,
            onTap: () => setState(() => _filter = NotificationFilter.all),
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Непрочитанные ($_unreadCount)',
            isSelected: _filter == NotificationFilter.unread,
            onTap: () => setState(() => _filter = NotificationFilter.unread),
            showDot: _unreadCount > 0 && _filter != NotificationFilter.unread,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Прочитанные',
            isSelected: _filter == NotificationFilter.read,
            onTap: () => setState(() => _filter = NotificationFilter.read),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool showDot = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
              )
                  : null,
              color: isSelected ? null : const Color(0xFF2A2A3C),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF0C0C1C) : const Color(0xFFB0B0C0),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (showDot)
            const Positioned(
              top: -2,
              right: -2,
              child: CircleAvatar(
                radius: 4,
                backgroundColor: Color(0xFFFF1A6B),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredNotifications.length,
      itemBuilder: (context, index) {
        final notification = _filteredNotifications[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + index * 50),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(-20 * (1 - value), 0),
                  child: child,
                ),
              );
            },
            child: _buildNotificationCard(notification),
          ),
        );
      },
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return GestureDetector(
      onTap: () {
        if (!notification.read) {
          _markAsRead(notification.id);
        }
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Unread indicator
            if (!notification.read)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: notification.type.gradientColors,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        notification.type.icon,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                style: TextStyle(
                                  color: notification.read
                                      ? const Color(0xFFB0B0C0)
                                      : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _deleteNotification(notification.id),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFF8A8A9E),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        if (notification.city != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Color(0xFF8A8A9E),
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                notification.city!,
                                style: const TextStyle(
                                  color: Color(0xFF8A8A9E),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          notification.message,
                          style: TextStyle(
                            color: notification.read
                                ? const Color(0xFF8A8A9E)
                                : const Color(0xFFB0B0C0),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              notification.time,
                              style: const TextStyle(
                                color: Color(0xFF8A8A9E),
                                fontSize: 12,
                              ),
                            ),
                            if (notification.action != null)
                              GestureDetector(
                                onTap: () {
                                  // Handle action
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    notification.action!.label,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C1C),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
              ).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.notifications_off_outlined,
                color: Color(0xFF8A8A9E),
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _getEmptyStateText(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getEmptyStateSubtext(),
            style: const TextStyle(
              color: Color(0xFF8A8A9E),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getEmptyStateText() {
    switch (_filter) {
      case NotificationFilter.unread:
        return 'Нет непрочитанных';
      case NotificationFilter.read:
        return 'Нет прочитанных';
      default:
        return 'Нет уведомлений';
    }
  }

  String _getEmptyStateSubtext() {
    switch (_filter) {
      case NotificationFilter.unread:
        return 'Все уведомления прочитаны';
      case NotificationFilter.read:
        return 'У вас пока нет прочитанных уведомлений';
      default:
        return 'У вас пока нет уведомлений';
    }
  }

  Widget _buildClearAllButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: _clearAll,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFFF1A6B).withOpacity(0.5),
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.delete_sweep,
                color: Color(0xFFFF1A6B),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Очистить все уведомления',
                style: TextStyle(
                  color: Color(0xFFFF1A6B),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Enums and Models
enum NotificationFilter { all, unread, read }

enum NotificationType {
  alert,
  success,
  event,
  document,
  location,
  payment;

  IconData get icon {
    switch (this) {
      case NotificationType.alert:
        return Icons.warning_amber_rounded;
      case NotificationType.success:
        return Icons.check_circle_outline;
      case NotificationType.event:
        return Icons.calendar_today;
      case NotificationType.document:
        return Icons.description_outlined;
      case NotificationType.location:
        return Icons.location_on_outlined;
      case NotificationType.payment:
        return Icons.credit_card_outlined;
    }
  }

  List<Color> get gradientColors {
    switch (this) {
      case NotificationType.alert:
        return [const Color(0xFFFF1A6B), const Color(0xFFAA0044)];
      case NotificationType.success:
        return [const Color(0xFF00E676), const Color(0xFF00AA55)];
      case NotificationType.event:
        return [const Color(0xFFAA00FF), const Color(0xFF7700BB)];
      case NotificationType.document:
        return [const Color(0xFF00F0FF), const Color(0xFF0088AA)];
      case NotificationType.location:
        return [const Color(0xFF00F0FF), const Color(0xFFAA00FF)];
      case NotificationType.payment:
        return [const Color(0xFFFFB800), const Color(0xFFAA7700)];
    }
  }
}

class NotificationItem {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final String time;
  final bool read;
  final String? city;
  final NotificationAction? action;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    required this.read,
    this.city,
    this.action,
  });

  NotificationItem copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? message,
    String? time,
    bool? read,
    String? city,
    NotificationAction? action,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      read: read ?? this.read,
      city: city ?? this.city,
      action: action ?? this.action,
    );
  }
}

class NotificationAction {
  final String label;

  NotificationAction({required this.label});
}