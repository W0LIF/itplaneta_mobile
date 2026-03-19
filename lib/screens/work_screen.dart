import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/glass_card.dart';
import '../components/bottom_nav.dart';
import '../theme/app_colors.dart';
import '../router.dart';

class WorkScreen extends StatefulWidget {
  const WorkScreen({super.key});

  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> with TickerProviderStateMixin {
  String _activeTab = 'all';

  late final AnimationController _animationController;

  final List<Category> _categories = [
    Category(id: 'all', label: 'Все', icon: Icons.work),
    Category(id: 'it', label: 'IT', icon: Icons.code),
    Category(id: 'office', label: 'Офис', icon: Icons.business),
    Category(id: 'education', label: 'Образование', icon: Icons.school),
    Category(id: 'service', label: 'Услуги', icon: Icons.people),
  ];

  final List<Job> _jobs = [
    Job(
      id: '1',
      title: 'Frontend разработчик (React)',
      company: 'TechSamara',
      category: 'it',
      icon: Icons.code,
      salary: '120 000 - 180 000₽',
      location: 'Самара, Московское шоссе',
      type: 'Полная занятость',
      experience: 'От 2 лет',
      rating: 4.8,
      applicants: 12,
      postedDate: 'Сегодня',
      logoUrl: 'https://images.unsplash.com/photo-1549923746-c502d488b3ea?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
    Job(
      id: '2',
      title: 'Менеджер по продажам',
      company: 'Волга Трейд',
      category: 'office',
      icon: Icons.business,
      salary: '80 000 - 150 000₽',
      location: 'Самара, Центр',
      type: 'Полная занятость',
      experience: 'От 1 года',
      rating: 4.5,
      applicants: 28,
      postedDate: 'Вчера',
      logoUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
    Job(
      id: '3',
      title: 'Преподаватель английского языка',
      company: 'Языковой центр "Полиглот"',
      category: 'education',
      icon: Icons.school,
      salary: '50 000 - 90 000₽',
      location: 'Самара, Ново-Садовая',
      type: 'Гибкий график',
      experience: 'Без опыта',
      rating: 4.7,
      applicants: 15,
      postedDate: '2 дня назад',
      logoUrl: 'https://images.unsplash.com/photo-1524178232363-1fb2b075b655?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
    Job(
      id: '4',
      title: 'Бариста',
      company: 'Кофейня "Аромат"',
      category: 'service',
      icon: Icons.coffee,
      salary: '40 000 - 60 000₽',
      location: 'Самара, Ленинградская',
      type: 'Сменный график',
      experience: 'Без опыта',
      applicants: 35,
      postedDate: 'Сегодня',
      logoUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
    Job(
      id: '5',
      title: 'Python разработчик',
      company: 'DataLab',
      category: 'it',
      icon: Icons.code,
      salary: '150 000 - 220 000₽',
      location: 'Самара, Удаленная работа',
      type: 'Полная занятость',
      experience: 'От 3 лет',
      rating: 4.9,
      applicants: 8,
      postedDate: 'Вчера',
      logoUrl: 'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
    Job(
      id: '6',
      title: 'Курьер доставки',
      company: 'Яндекс.Еда',
      category: 'service',
      icon: Icons.delivery_dining,
      salary: '60 000 - 100 000₽',
      location: 'Самара, любой район',
      type: 'Свободный график',
      experience: 'Без опыта',
      applicants: 42,
      postedDate: 'Сегодня',
      logoUrl: 'https://images.unsplash.com/photo-1586880244406-556ebe35f282?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80',
    ),
  ];

  List<Job> get _filteredJobs {
    return _activeTab == 'all'
        ? _jobs
        : _jobs.where((job) => job.category == _activeTab).toList();
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context, isDark),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    _buildTopBanner(isDark),
                    const SizedBox(height: 16),
                    _buildDevelopmentBlock(isDark), // ✅ Блок "В разработке"
                    const SizedBox(height: 24),
                    _buildJobsList(context, isDark),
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

  Widget _buildDevelopmentBlock(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFFFFA500).withOpacity(0.2), const Color(0xFFFF4500).withOpacity(0.2)]
                      : [const Color(0xFFFFA500).withOpacity(0.1), const Color(0xFFFF4500).withOpacity(0.1)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.construction,
                  size: 40,
                  color: isDark ? const Color(0xFFFFA500) : const Color(0xFFFF4500),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Раздел в разработке',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Мы работаем над улучшением сервиса\nСкоро здесь появятся новые функции',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.65, // 65% готовности
              backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? const Color(0xFFFFA500) : const Color(0xFFFF4500),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Готовность: 65%',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? const Color(0xFFFFA500) : const Color(0xFFFF4500),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),

          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip({
    required bool isDark,
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? const Color(0xFFFFA500).withOpacity(0.3)
              : const Color(0xFFFF4500).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? const Color(0xFFFFA500) : const Color(0xFFFF4500),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
          ),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            isDark ? const Color(0xFF1A1A2E).withOpacity(0.8) : Colors.white.withOpacity(0.8),
            isDark ? const Color(0xFF1A1A2E).withOpacity(0.8) : Colors.white.withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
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
                          'Работа',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.cosmicBlack,
                          ),
                        ),
                        Text(
                          '${_filteredJobs.length} вакансий',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? AppColors.microText : const Color(0xFF5A5A6E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 16),
                _buildCategoryTabs(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(bool isDark) {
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: isActive
                      ? LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF00E676), const Color(0xFF00AA55)]
                        : [const Color(0xFF00CC66), const Color(0xFF00AA55)],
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
                      size: 16,
                      color: isActive
                          ? (isDark ? AppColors.cosmicBlack : Colors.white)
                          : isDark
                          ? const Color(0xFFB0B0C0)
                          : const Color(0xFF5A5A6E),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category.label,
                      style: TextStyle(
                        color: isActive
                            ? (isDark ? AppColors.cosmicBlack : Colors.white)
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

  Widget _buildTopBanner(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF00E676), const Color(0xFF00AA55)]
                      : [const Color(0xFF00CC66), const Color(0xFF00AA55)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Рынок труда в Самаре',
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.cosmicBlack,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+15% новых вакансий за неделю • Средняя зарплата: 85 000₽',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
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

  Widget _buildJobsList(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(_filteredJobs.length, (index) {
          final job = _filteredJobs[index];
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
              child: _buildJobCard(context, isDark, job),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCompanyLogo(String? logoUrl, bool isDark) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: logoUrl == null
            ? LinearGradient(
          colors: isDark
              ? [const Color(0xFF00E676).withOpacity(0.2), const Color(0xFF00AA55).withOpacity(0.2)]
              : [const Color(0xFF00CC66).withOpacity(0.2), const Color(0xFF00AA55).withOpacity(0.2)],
        )
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: logoUrl != null
            ? Image.network(
          logoUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade200,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                      : null,
                  color: isDark ? const Color(0xFF00E676) : const Color(0xFF00CC66),
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade200,
              child: Center(
                child: Icon(
                  Icons.business,
                  color: isDark ? const Color(0xFF00E676) : const Color(0xFF00AA55),
                  size: 28,
                ),
              ),
            );
          },
        )
            : Center(
          child: Icon(
            Icons.business,
            color: isDark ? const Color(0xFF00E676) : const Color(0xFF00AA55),
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, bool isDark, Job job) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompanyLogo(job.logoUrl, isDark),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : AppColors.cosmicBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            job.company,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (job.postedDate == 'Сегодня')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF00E676).withOpacity(0.2)
                              : const Color(0xFF00CC66).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Новое',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isDark ? const Color(0xFF00E676) : const Color(0xFF00AA55),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF00E676).withOpacity(0.1), const Color(0xFF00AA55).withOpacity(0.1)]
                          : [const Color(0xFF00CC66).withOpacity(0.1), const Color(0xFF00AA55).withOpacity(0.1)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.attach_money,
                        color: isDark ? const Color(0xFF00E676) : const Color(0xFF00AA55),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        job.salary,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : AppColors.cosmicBlack,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        isDark: isDark,
                        icon: Icons.location_on,
                        label: 'Локация',
                        value: job.location,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        isDark: isDark,
                        icon: Icons.access_time,
                        label: 'Формат',
                        value: job.type,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        isDark: isDark,
                        icon: Icons.school,
                        label: 'Опыт',
                        value: job.experience,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        isDark: isDark,
                        icon: Icons.people,
                        label: 'Откликов',
                        value: job.applicants.toString(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (job.rating != null)
                  Row(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: const Color(0xFFFFD700),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            job.rating!.toStringAsFixed(1),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : AppColors.cosmicBlack,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Рейтинг работодателя',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    // TODO: Navigate to job application
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF00E676), const Color(0xFF00AA55)]
                            : [const Color(0xFF00CC66), const Color(0xFF00AA55)],
                      ),
                      boxShadow: isDark
                          ? [
                        BoxShadow(
                          color: const Color(0xFF00E676).withOpacity(0.5),
                          blurRadius: 20,
                        )
                      ]
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'ОТКЛИКНУТЬСЯ',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required bool isDark,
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
              size: 14,
              color: isDark ? const Color(0xFF00F0FF) : const Color(0xFF0088DD),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : AppColors.cosmicBlack,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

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

class Job {
  final String id;
  final String title;
  final String company;
  final String category;
  final IconData icon;
  final String salary;
  final String location;
  final String type;
  final String experience;
  final double? rating;
  final int applicants;
  final String postedDate;
  final String? logoUrl;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.category,
    required this.icon,
    required this.salary,
    required this.location,
    required this.type,
    required this.experience,
    this.rating,
    required this.applicants,
    required this.postedDate,
    this.logoUrl,
  });
}