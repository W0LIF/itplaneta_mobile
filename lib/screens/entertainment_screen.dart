import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/glass_card.dart';
import '../components/bottom_nav.dart';
import '../theme/app_colors.dart';
import '../router.dart';

// Добавляем определение класса Category
class Category {
  final String id;
  final String label;
  final IconData icon;

  Category({
    required this.id,
    required this.label,
    required this.icon,
  });
}

// Добавляем определение класса Event
class Event {
  final String id;
  final String title;
  final String category;
  final IconData icon;
  final String venue;
  final String date;
  final String time;
  final String price;
  final double? rating;
  final int? ticketsLeft;

  Event({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.venue,
    required this.date,
    required this.time,
    required this.price,
    this.rating,
    this.ticketsLeft,
  });
}

class EntertainmentScreen extends StatefulWidget {
  const EntertainmentScreen({super.key});

  @override
  State<EntertainmentScreen> createState() => _EntertainmentScreenState();
}

class _EntertainmentScreenState extends State<EntertainmentScreen> with TickerProviderStateMixin {
  String _activeTab = 'all';

  final List<Category> _categories = [
    Category(id: 'all', label: 'Все', icon: Icons.celebration),
    Category(id: 'cinema', label: 'Кино', icon: Icons.movie),
    Category(id: 'theater', label: 'Театр', icon: Icons.theater_comedy),
    Category(id: 'concerts', label: 'Концерты', icon: Icons.music_note),
    Category(id: 'exhibitions', label: 'Выставки', icon: Icons.palette),
  ];

  final List<Event> _events = [
    Event(
      id: '1',
      title: 'Драмтеатр «Гроза»',
      category: 'theater',
      icon: Icons.theater_comedy,
      venue: 'Самарский академический театр драмы',
      date: 'Сегодня',
      time: '19:00',
      price: '500-1500₽',
      rating: 4.8,
      ticketsLeft: 12,
    ),
    Event(
      id: '2',
      title: 'Аватар: Путь воды',
      category: 'cinema',
      icon: Icons.movie,
      venue: 'IMAX Космопорт',
      date: 'Сегодня',
      time: '18:30, 21:15',
      price: '450₽',
      rating: 4.5,
      ticketsLeft: 25,
    ),
    Event(
      id: '3',
      title: 'Концерт симфонического оркестра',
      category: 'concerts',
      icon: Icons.music_note,
      venue: 'Филармония',
      date: '15 марта',
      time: '19:30',
      price: '800-2000₽',
      rating: 4.9,
      ticketsLeft: 8,
    ),
    Event(
      id: '4',
      title: 'Выставка современного искусства',
      category: 'exhibitions',
      icon: Icons.palette,
      venue: 'Художественный музей',
      date: 'До 25 марта',
      time: '10:00-20:00',
      price: '300₽',
      rating: 4.6,
    ),
    Event(
      id: '5',
      title: 'Stand-up вечер',
      category: 'concerts',
      icon: Icons.mic,
      venue: 'Бар "Максимилианс"',
      date: 'Завтра',
      time: '20:00',
      price: '600₽',
      rating: 4.7,
      ticketsLeft: 15,
    ),
    Event(
      id: '6',
      title: 'Балет «Щелкунчик»',
      category: 'theater',
      icon: Icons.theater_comedy,
      venue: 'Театр Оперы и Балета',
      date: '18 марта',
      time: '18:00',
      price: '1000-3000₽',
      rating: 4.9,
      ticketsLeft: 5,
    ),
  ];

  List<Event> get _filteredEvents {
    return _activeTab == 'all'
        ? _events
        : _events.where((event) => event.category == _activeTab).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(isDark, isSmallScreen),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: isSmallScreen ? 80 : 100),
                child: Column(
                  children: [
                    _buildEventsList(isDark, isSmallScreen),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  Widget _buildHeader(bool isDark, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
          ),
        ),
        color: isDark ? const Color(0xFF1A1A2E).withOpacity(0.8) : Colors.white.withOpacity(0.8),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, AppRouter.hub),
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : AppColors.cosmicBlack,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          'Развлечения',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 20 : 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.cosmicBlack,
                          ),
                        ),
                        Text(
                          '${_filteredEvents.length} мероприятий',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 12 : 14,
                            color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: isSmallScreen ? 40 : 48),
                  ],
                ),
                const SizedBox(height: 16),
                _buildCategoryTabs(isDark, isSmallScreen),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(bool isDark, bool isSmallScreen) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isActive = _activeTab == category.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _activeTab = category.id;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 12 : 16,
                  vertical: isSmallScreen ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: isActive
                      ? LinearGradient(
                    colors: isDark
                        ? [const Color(0xFFAA00FF), const Color(0xFF6600AA)]
                        : [const Color(0xFF8800DD), const Color(0xFF6600AA)],
                  )
                      : null,
                  color: isActive
                      ? null
                      : isDark
                      ? const Color(0xFF2A2A3C)
                      : Colors.white,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      category.icon,
                      size: isSmallScreen ? 14 : 16,
                      color: isActive
                          ? Colors.white
                          : isDark
                          ? const Color(0xFFB0B0C0)
                          : const Color(0xFF5A5A6E),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category.label,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 14,
                        color: isActive
                            ? Colors.white
                            : isDark
                            ? const Color(0xFFB0B0C0)
                            : const Color(0xFF5A5A6E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventsList(bool isDark, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
      child: Column(
        children: List.generate(_filteredEvents.length, (index) {
          final event = _filteredEvents[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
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
              child: _buildEventCard(isDark, isSmallScreen, event),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEventCard(bool isDark, bool isSmallScreen, Event event) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: isSmallScreen ? 48 : 56,
                      height: isSmallScreen ? 48 : 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFFAA00FF), const Color(0xFF6600AA)]
                              : [const Color(0xFF8800DD), const Color(0xFF6600AA)],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          event.icon,
                          color: Colors.white,
                          size: isSmallScreen ? 24 : 28,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 16 : 18,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : AppColors.cosmicBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: isSmallScreen ? 12 : 14,
                                color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  event.venue,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 12 : 14,
                                    color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (event.rating != null)
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: const Color(0xFFFFD700),
                            size: isSmallScreen ? 18 : 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.rating!.toStringAsFixed(1),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : AppColors.cosmicBlack,
                              fontSize: isSmallScreen ? 12 : 14,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildEventInfoGrid(isDark, isSmallScreen, event),
                const SizedBox(height: 16),
                if (event.ticketsLeft != null && event.ticketsLeft! < 20)
                  _buildTicketsAlert(isDark, isSmallScreen, event),
                const SizedBox(height: 16),
                _buildBuyButton(isDark, isSmallScreen),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventInfoGrid(bool isDark, bool isSmallScreen, Event event) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoItem(
            isDark: isDark,
            isSmallScreen: isSmallScreen,
            icon: Icons.calendar_today,
            label: 'Дата',
            value: event.date,
          ),
        ),
        Expanded(
          child: _buildInfoItem(
            isDark: isDark,
            isSmallScreen: isSmallScreen,
            icon: Icons.access_time,
            label: 'Время',
            value: event.time,
          ),
        ),
        Expanded(
          child: _buildInfoItem(
            isDark: isDark,
            isSmallScreen: isSmallScreen,
            icon: Icons.confirmation_number,
            label: 'Билеты',
            value: event.price,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem({
    required bool isDark,
    required bool isSmallScreen,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: isSmallScreen ? 14 : 16,
              color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: isSmallScreen ? 10 : 12,
                color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 12 : 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : AppColors.cosmicBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildTicketsAlert(bool isDark, bool isSmallScreen, Event event) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFFFF1A6B).withOpacity(0.1)
            : const Color(0xFFDD1155).withOpacity(0.1),
        border: Border.all(
          color: isDark
              ? const Color(0xFFFF1A6B).withOpacity(0.3)
              : const Color(0xFFDD1155).withOpacity(0.3),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '⚡ Осталось всего ${event.ticketsLeft} билетов!',
        style: TextStyle(
          fontSize: isSmallScreen ? 12 : 14,
          color: isDark ? const Color(0xFFFF1A6B) : const Color(0xFFDD1155),
        ),
      ),
    );
  }

  Widget _buildBuyButton(bool isDark, bool isSmallScreen) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        // TODO: Navigate to ticket purchase
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 12 : 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFFAA00FF), const Color(0xFF6600AA)]
                : [const Color(0xFF8800DD), const Color(0xFF6600AA)],
          ),
          boxShadow: isDark
              ? [
            BoxShadow(
              color: const Color(0xFFAA00FF).withOpacity(0.5),
              blurRadius: 20,
            )
          ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.confirmation_number,
              color: Colors.white,
              size: isSmallScreen ? 18 : 20,
            ),
            const SizedBox(width: 8),
            Text(
              'КУПИТЬ БИЛЕТ',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: isSmallScreen ? 12 : 14,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: Colors.white,
              size: isSmallScreen ? 14 : 16,
            ),
          ],
        ),
      ),
    );
  }
}