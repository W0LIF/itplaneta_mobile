import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui' show ImageFilter;
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../components/bottom_nav.dart';
import '../router.dart';
import '../theme/app_colors.dart';
import '../models/task.dart'; // Импортируем вашу модель Task

class TaskTracker extends StatefulWidget {
  const TaskTracker({super.key});

  @override
  State<TaskTracker> createState() => _TaskTrackerState();
}

class _TaskTrackerState extends State<TaskTracker> with TickerProviderStateMixin {
  late final AnimationController _bgAnimation;

  List<Task> _tasks = [];
  bool _showAddModal = false;

  // New task form
  String _newTaskTitle = '';
  String _newTaskDetail = '';
  String _newTaskDeadline = '';
  TaskCategory _selectedCategory = TaskCategory.documents;

  TaskStatus _activeStatusFilter = TaskStatus.active;
  TaskCategory _activeCategoryFilter = TaskCategory.all;

  @override
  void initState() {
    super.initState();

    _bgAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    // Initialize with sample tasks
    _tasks = [
      Task(
        id: '1',
        title: 'Позвонить в МФЦ',
        icon: Icons.description,
        category: TaskCategory.documents,
        status: TaskStatus.active,
        deadline: '15.03.2026',
        detail: 'Узнать график работы и записаться на прием',
        progress: 30,
        currentStep: 'Запись',
      ),
      Task(
        id: '2',
        title: 'Купить билет в театр',
        icon: Icons.movie,
        category: TaskCategory.transport,
        status: TaskStatus.completed,
        deadline: '12.03.2026',
        detail: 'Драмтеатр «Гроза» на субботу',
        progress: 100,
        currentStep: 'Готово',
      ),
    ];
  }

  @override
  void dispose() {
    _bgAnimation.dispose();
    super.dispose();
  }

  List<Task> get _filteredTasks {
    return _tasks.where((task) {
      // Фильтр по статусу
      bool statusMatch = _activeStatusFilter == TaskStatus.active
          ? task.status != TaskStatus.completed
          : _activeStatusFilter == TaskStatus.completed
          ? task.status == TaskStatus.completed
          : true;

      // Фильтр по категории
      bool categoryMatch = task.matchesCategory(_activeCategoryFilter);

      return statusMatch && categoryMatch;
    }).toList();
  }

  int get _activeTasksCount => _tasks.where((t) => t.status != TaskStatus.completed).length;
  int get _completedTasksCount => _tasks.where((t) => t.status == TaskStatus.completed).length;

  void _handleAddTask() {
    if (_newTaskTitle.trim().isEmpty) return;

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _newTaskTitle,
      icon: _getIconForCategory(_selectedCategory),
      category: _selectedCategory,
      status: TaskStatus.active,
      deadline: _newTaskDeadline.isNotEmpty ? _newTaskDeadline : null,
      detail: _newTaskDetail.isNotEmpty ? _newTaskDetail : null,
      progress: 0,
      currentStep: 'Новая',
    );

    setState(() {
      _tasks.insert(0, newTask);
      _newTaskTitle = '';
      _newTaskDetail = '';
      _newTaskDeadline = '';
      _selectedCategory = TaskCategory.documents;
      _showAddModal = false;
    });
  }

  IconData _getIconForCategory(TaskCategory category) {
    switch (category) {
      case TaskCategory.documents:
        return Icons.description;
      case TaskCategory.payments:
        return Icons.payment;
      case TaskCategory.utilities:
        return Icons.home;
      case TaskCategory.transport:
        return Icons.directions_car;
      default:
        return Icons.task;
    }
  }

  void _handleToggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final task = _tasks[index];
        _tasks[index] = Task(
          id: task.id,
          title: task.title,
          icon: task.icon,
          category: task.category,
          status: task.status == TaskStatus.completed
              ? TaskStatus.active
              : TaskStatus.completed,
          deadline: task.deadline,
          detail: task.detail,
          progress: task.status == TaskStatus.completed ? 0 : 100,
          currentStep: task.status == TaskStatus.completed ? 'Новая' : 'Готово',
        );
      }
    });
  }

  void _handleDeleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
  }

  void _handleUpdateTask(Task updatedTask) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Future<void> _openTaskDetail(Task task) async {
    final result = await Navigator.pushNamed(
      context,
      AppRouter.taskDetail,
      arguments: task,
    );

    if (result != null) {
      if (result is Map && result['delete'] == true) {
        _handleDeleteTask(result['id']);
      } else if (result is Task) {
        _handleUpdateTask(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(isDark),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(isDark),
                Expanded(
                  child: _tasks.isEmpty
                      ? _buildEmptyState(isDark)
                      : _buildTasksList(isDark),
                ),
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

          // Add Task Modal
          if (_showAddModal)
            _buildAddTaskModal(isDark),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground(bool isDark) {
    return AnimatedBuilder(
      animation: _bgAnimation,
      builder: (context, child) {
        return Positioned(
          top: MediaQuery.of(context).size.height * 0.1,
          right: -100,
          child: Transform.scale(
            scale: 1 + _bgAnimation.value * 0.3,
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
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
          ),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            isDark ? const Color(0xFF1A1A2E).withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
            isDark ? const Color(0xFF1A1A2E).withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Top row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildIconButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
                      isDark: isDark,
                    ),
                    Column(
                      children: [
                        Text(
                          'Мой планер',
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.cosmicBlack,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_activeTasksCount активных • $_completedTasksCount выполнено',
                          style: TextStyle(
                            color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    _buildAddButton(isDark),
                  ],
                ),
                const SizedBox(height: 16),

                // Filter tabs
                _buildFilterTabs(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
          shape: BoxShape.circle,
          border: isDark ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Icon(
          icon,
          color: isDark ? Colors.white : AppColors.cosmicBlack,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildAddButton(bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _showAddModal = true),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.electricCyan, AppColors.vibrantPurple]
                : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppColors.electricCyan : const Color(0xFF0088DD))
                  .withValues(alpha: 0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildFilterTabs(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(
                label: 'Активные',
                isSelected: _activeStatusFilter == TaskStatus.active,
                isDark: isDark,
                onTap: () => setState(() {
                  _activeStatusFilter = TaskStatus.active;
                }),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: 'Выполненные',
                isSelected: _activeStatusFilter == TaskStatus.completed,
                isDark: isDark,
                onTap: () => setState(() {
                  _activeStatusFilter = TaskStatus.completed;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Category filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: TaskCategory.values.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildFilterChip(
                  label: category.displayName,
                  isSelected: _activeCategoryFilter == category,
                  isDark: isDark,
                  onTap: () => setState(() {
                    _activeCategoryFilter = category;
                  }),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
            colors: isDark
                ? [AppColors.electricCyan, AppColors.vibrantPurple]
                : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
          )
              : null,
          color: isSelected
              ? null
              : isDark
              ? const Color(0xFF2A2A3C)
              : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: isSelected
              ? null
              : Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey.shade200,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.cosmicBlack : Colors.white)
                : isDark
                ? const Color(0xFFB0B0C0)
                : const Color(0xFF5A5A6E),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList(bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredTasks.length,
      itemBuilder: (context, index) {
        final task = _filteredTasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + (index * 50)),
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
            child: _buildTaskCard(task, isDark),
          ),
        );
      },
    );
  }

  Widget _buildTaskCard(Task task, bool isDark) {
    return GestureDetector(
      onTap: () => _openTaskDetail(task),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status icon
            GestureDetector(
              onTap: () {
                _handleToggleTask(task.id);
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [task.status.startColor, task.status.endColor],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  task.status.icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      color: task.status == TaskStatus.completed
                          ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                          : (isDark ? Colors.white : AppColors.cosmicBlack),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      decoration: task.status == TaskStatus.completed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (task.detail != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.detail!,
                      style: TextStyle(
                        color: task.status == TaskStatus.completed
                            ? (isDark ? const Color(0xFF6A6A7E) : const Color(0xFF8A8A9E))
                            : (isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E)),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (task.deadline != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'До ${task.deadline}',
                          style: TextStyle(
                            color: isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.progress != null && task.status != TaskStatus.completed) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: task.progress! / 100,
                        backgroundColor: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          task.status.startColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Delete button
            GestureDetector(
              onTap: () {
                _handleDeleteTask(task.id);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.delete_outline,
                  color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(
              scale: 0.8 + 0.2 * value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                      border: Border.all(
                        color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
                      ),
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getEmptyStateTitle(),
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.cosmicBlack,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getEmptyStateSubtitle(),
                    style: TextStyle(
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getEmptyStateTitle() {
    if (_activeStatusFilter == TaskStatus.completed) {
      return 'Нет выполненных задач';
    } else if (_activeCategoryFilter != TaskCategory.all) {
      return 'Нет задач в категории ${_activeCategoryFilter.displayName}';
    } else {
      return 'Нет активных задач';
    }
  }

  String _getEmptyStateSubtitle() {
    if (_activeStatusFilter == TaskStatus.completed) {
      return 'Вы пока не выполнили ни одной задачи';
    } else if (_activeCategoryFilter != TaskCategory.all) {
      return 'Попробуйте выбрать другую категорию';
    } else {
      return 'Добавьте свою первую задачу, нажав на кнопку +';
    }
  }

  Widget _buildAddTaskModal(bool isDark) {
    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: () => setState(() => _showAddModal = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            color: Colors.black.withValues(alpha: 0.6),
          ),
        ),

        // Modal
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.9 + 0.1 * value,
                child: Opacity(
                  opacity: value,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Новая задача',
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _showAddModal = false),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.close,
                                    color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Category selection
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Категория',
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    TaskCategory.documents,
                                    TaskCategory.payments,
                                    TaskCategory.utilities,
                                    TaskCategory.transport,
                                  ].map((category) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: _buildFilterChip(
                                        label: category.displayName,
                                        isSelected: _selectedCategory == category,
                                        isDark: isDark,
                                        onTap: () {
                                          setState(() {
                                            _selectedCategory = category;
                                          });
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Title input
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Название задачи *',
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: TextField(
                                  autofocus: true,
                                  onChanged: (value) => _newTaskTitle = value,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Например: Купить билеты в кино',
                                    hintStyle: TextStyle(
                                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Detail input
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Описание',
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: TextField(
                                  maxLines: 3,
                                  onChanged: (value) => _newTaskDetail = value,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Дополнительные детали...',
                                    hintStyle: TextStyle(
                                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Deadline input
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Срок выполнения',
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: TextField(
                                  onChanged: (value) => _newTaskDeadline = value,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'ДД.ММ.ГГГГ',
                                    hintStyle: TextStyle(
                                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Actions
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _showAddModal = false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Отмена',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _newTaskTitle.trim().isEmpty ? null : _handleAddTask,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      gradient: _newTaskTitle.trim().isEmpty
                                          ? null
                                          : LinearGradient(
                                        colors: isDark
                                            ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                            : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                                      ),
                                      color: _newTaskTitle.trim().isEmpty
                                          ? (isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade300)
                                          : null,
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Добавить',
                                        style: TextStyle(
                                          color: _newTaskTitle.trim().isEmpty
                                              ? (isDark ? const Color(0xFF8A8A9E) : Colors.grey.shade600)
                                              : (isDark ? AppColors.cosmicBlack : Colors.white),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}