import 'package:flutter/material.dart';
import '../models/task.dart';
import '../components/task_card.dart';
import '../components/glass_card.dart';
import '../theme/app_colors.dart';
import '../router.dart';
import 'dart:ui' as ui;
class TaskTracker extends StatefulWidget {
  const TaskTracker({super.key});

  @override
  State<TaskTracker> createState() => _TaskTrackerState();
}

class _TaskTrackerState extends State<TaskTracker> with TickerProviderStateMixin {
  TaskCategory _activeTab = TaskCategory.all;
  late final AnimationController _headerAnimation;

  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Замена паспорта в 20 лет',
      icon: Icons.description,
      category: TaskCategory.documents,
      status: TaskStatus.active,
      deadline: 'Осталось: 25 дней',
      progress: 60,
      currentStep: 'Шаг 3 из 5: Медицинская справка',
    ),
    Task(
      id: '2',
      title: 'Оплата парковки за март',
      icon: Icons.credit_card,
      category: TaskCategory.payments,
      status: TaskStatus.overdue,
      deadline: 'Просрочено на 3 дня',
      detail: 'Штраф: 500₽ + долг 1200₽',
    ),
    Task(
      id: '3',
      title: 'Оформление загранпаспорта',
      icon: Icons.description,
      category: TaskCategory.documents,
      status: TaskStatus.completed,
      deadline: 'Выполнено: 15.02.2025',
    ),
    Task(
      id: '4',
      title: 'Передача показаний счетчиков',
      icon: Icons.home,
      category: TaskCategory.utilities,
      status: TaskStatus.active,
      deadline: 'До 25.02.2025',
      progress: 0,
      currentStep: 'Начать',
    ),
  ];

  final List<TabItem> _tabs = const [
    TabItem(id: TaskCategory.all, label: 'Все'),
    TabItem(id: TaskCategory.documents, label: 'Документы'),
    TabItem(id: TaskCategory.payments, label: 'Платежи'),
    TabItem(id: TaskCategory.utilities, label: 'ЖКХ'),
    TabItem(id: TaskCategory.transport, label: 'Транспорт'),
  ];

  @override
  void initState() {
    super.initState();
    _headerAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _headerAnimation.dispose();
    super.dispose();
  }

  int get _activeTasksCount {
    return _tasks.where((t) => t.status == TaskStatus.active).length;
  }

  int get _overdueTasksCount {
    return _tasks.where((t) => t.status == TaskStatus.overdue).length;
  }

  List<Task> get _filteredTasks {
    return _tasks.where((task) => task.matchesCategory(_activeTab)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cosmicBlack,
      body: CustomScrollView(
        slivers: [
          // Header with blur effect
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: AppColors.darkBlue.withOpacity(0.8),
                  child: FlexibleSpaceBar(
                    titlePadding: EdgeInsets.zero,
                    title: SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          _buildHeader(),
                          _buildTabs(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Tasks list
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  if (index >= _filteredTasks.length) return null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TaskCard(
                      task: _filteredTasks[index],
                      index: index,
                      onAction: () {
                        // TODO: Handle task action
                      },
                    ),
                  );
                },
                childCount: _filteredTasks.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: _headerAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Back button
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.white,
                size: 20,
              ),
            ),

            const Expanded(
              child: Column(
                children: [
                  Text(
                    'Мои дела в городе',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'активных, просрочено',
                    style: TextStyle(
                      color: AppColors.microText,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 20), // Spacer for balance
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          final tab = _tabs[index];
          final isActive = _activeTab == tab.id;

          return GestureDetector(
            onTap: () {
              setState(() {
                _activeTab = tab.id;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isActive
                    ? const LinearGradient(
                  colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
                    : null,
                color: isActive ? null : const Color(0xFF2A2A3C),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: Text(
                  tab.label,
                  style: TextStyle(
                    color: isActive ? AppColors.cosmicBlack : AppColors.lightGray,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Вспомогательный класс для табов
class TabItem {
  final TaskCategory id;
  final String label;

  const TabItem({
    required this.id,
    required this.label,
  });
}