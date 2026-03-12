// lib/screens/task_detail_screen.dart
import 'package:flutter/material.dart';
import 'dart:ui' show ImageFilter;
import '../components/glass_card.dart';
import '../components/neo_button.dart';
import '../router.dart';
import '../theme/app_colors.dart';
import '../models/task.dart'; // Импортируем вашу модель Task

class TaskDetailScreen extends StatefulWidget {
  final Task task;

  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> with TickerProviderStateMixin {
  late final AnimationController _bgAnimation;
  late TaskStatus _currentStatus;
  late TextEditingController _titleController;
  late TextEditingController _detailController;
  late TextEditingController _deadlineController;
  late int _progress;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _bgAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _currentStatus = widget.task.status;
    _progress = widget.task.progress ?? 0;
    _titleController = TextEditingController(text: widget.task.title);
    _detailController = TextEditingController(text: widget.task.detail ?? '');
    _deadlineController = TextEditingController(text: widget.task.deadline ?? '');
  }

  @override
  void dispose() {
    _bgAnimation.dispose();
    _titleController.dispose();
    _detailController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  void _toggleComplete() {
    setState(() {
      if (_currentStatus == TaskStatus.completed) {
        _currentStatus = TaskStatus.active;
        _progress = 0;
      } else {
        _currentStatus = TaskStatus.completed;
        _progress = 100;
      }
    });
  }

  void _updateProgress(int newProgress) {
    setState(() {
      _progress = newProgress.clamp(0, 100);
      if (_progress == 100) {
        _currentStatus = TaskStatus.completed;
      } else if (_currentStatus == TaskStatus.completed && _progress < 100) {
        _currentStatus = TaskStatus.active;
      }
    });
  }

  void _saveChanges() {
    setState(() => _isSaving = true);

    // Имитация сохранения
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isEditing = false;
        });

        // Возвращаем обновленную задачу
        final updatedTask = Task(
          id: widget.task.id,
          title: _titleController.text,
          icon: widget.task.icon,
          category: widget.task.category,
          status: _currentStatus,
          deadline: _deadlineController.text.isNotEmpty ? _deadlineController.text : null,
          detail: _detailController.text.isNotEmpty ? _detailController.text : null,
          progress: _progress,
          currentStep: _getCurrentStep(),
        );

        Navigator.pop(context, updatedTask);
      }
    });
  }

  String _getCurrentStep() {
    if (_currentStatus == TaskStatus.completed) return 'Готово';
    if (_progress == 0) return 'Новая';
    if (_progress < 30) return 'Начато';
    if (_progress < 70) return 'В процессе';
    if (_progress < 100) return 'Почти готово';
    return 'Готово';
  }

  void _deleteTask() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          'Удалить задачу?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Это действие нельзя отменить',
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
              Navigator.pop(context); // закрыть диалог
              Navigator.pop(context, {'delete': true, 'id': widget.task.id});
            },
            child: const Text(
              'Удалить',
              style: TextStyle(color: Color(0xFFFF1A6B)),
            ),
          ),
        ],
      ),
    );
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

          // Content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(isDark),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildCategoryCard(isDark),
                        const SizedBox(height: 16),
                        _buildTaskContent(isDark),
                        const SizedBox(height: 16),
                        _buildTaskMeta(isDark),
                        const SizedBox(height: 16),
                        if (!_isEditing) _buildActions(isDark),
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
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                size: 20,
              ),
            ),
          ),

          // Title
          Text(
            'Детали задачи',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.cosmicBlack,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),

          // Edit/Save buttons
          _isEditing
              ? Row(
            children: [
              if (_isSaving)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                GestureDetector(
                  onTap: _saveChanges,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [AppColors.electricCyan, AppColors.vibrantPurple]
                            : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Сохранить',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          )
              : GestureDetector(
            onTap: () => setState(() => _isEditing = true),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.edit,
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _currentStatus.startColor,
                  _currentStatus.endColor,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.task.icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Категория',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.task.category.displayName,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _currentStatus.startColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentStatus == TaskStatus.completed ? 'Выполнено' :
              _currentStatus == TaskStatus.overdue ? 'Просрочено' : 'Активно',
              style: TextStyle(
                color: _currentStatus.startColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskContent(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status and title
          Row(
            children: [
              // Complete toggle
              if (!_isEditing)
                GestureDetector(
                  onTap: _toggleComplete,
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: _currentStatus == TaskStatus.completed
                        ? Icon(
                      Icons.check_circle,
                      color: isDark ? AppColors.emerald : const Color(0xFF00AA55),
                      size: 28,
                    )
                        : Icon(
                      Icons.circle_outlined,
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                      size: 28,
                    ),
                  ),
                ),

              // Title
              Expanded(
                child: _isEditing
                    ? TextField(
                  controller: _titleController,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Название задачи',
                    hintStyle: TextStyle(
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                    ),
                    border: InputBorder.none,
                  ),
                )
                    : Text(
                  widget.task.title,
                  style: TextStyle(
                    color: _currentStatus == TaskStatus.completed
                        ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                        : (isDark ? Colors.white : AppColors.cosmicBlack),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    decoration: _currentStatus == TaskStatus.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Description
          Text(
            'Описание',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.cosmicBlack,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _isEditing
              ? Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
              ),
            ),
            child: TextField(
              controller: _detailController,
              maxLines: 5,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.cosmicBlack,
              ),
              decoration: InputDecoration(
                hintText: 'Добавьте описание...',
                hintStyle: TextStyle(
                  color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          )
              : Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.task.detail ?? 'Нет описания',
              style: TextStyle(
                color: widget.task.detail == null
                    ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                    : (isDark ? const Color(0xFFB0B0C0) : const Color(0xFF5A5A6E)),
                fontSize: 14,
                fontStyle: widget.task.detail == null ? FontStyle.italic : null,
              ),
            ),
          ),

          if (_currentStatus != TaskStatus.completed && _isEditing) ...[
            const SizedBox(height: 20),
            Text(
              'Прогресс: $_progress%',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.cosmicBlack,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Slider(
              value: _progress.toDouble(),
              min: 0,
              max: 100,
              divisions: 10,
              activeColor: _currentStatus.startColor,
              inactiveColor: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade300,
              onChanged: (value) => _updateProgress(value.toInt()),
            ),
          ] else if (_currentStatus != TaskStatus.completed && widget.task.progress != null) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Прогресс',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${widget.task.progress}%',
                  style: TextStyle(
                    color: _currentStatus.startColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (widget.task.progress ?? 0) / 100,
                backgroundColor: isDark ? const Color(0xFF2A2A3C) : Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _currentStatus.startColor,
                ),
                minHeight: 8,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskMeta(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Детали',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.cosmicBlack,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // Current step
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flag,
                  color: _currentStatus.startColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Текущий шаг',
                    style: TextStyle(
                      color: Color(0xFF8A8A9E),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.task.currentStep ?? 'Не указан',
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.cosmicBlack,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Deadline
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _isEditing
                    ? TextField(
                  controller: _deadlineController,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.cosmicBlack,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'ДД.ММ.ГГГГ',
                    hintStyle: TextStyle(
                      color: isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E),
                    ),
                    border: InputBorder.none,
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Срок выполнения',
                      style: TextStyle(
                        color: Color(0xFF8A8A9E),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.task.deadline ?? 'Не указан',
                      style: TextStyle(
                        color: widget.task.deadline == null
                            ? (isDark ? const Color(0xFF8A8A9E) : const Color(0xFF5A5A6E))
                            : (isDark ? Colors.white : AppColors.cosmicBlack),
                        fontSize: 14,
                        fontStyle: widget.task.deadline == null ? FontStyle.italic : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActions(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _deleteTask,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: const Color(0xFFFF1A6B),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Удалить',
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
        ),
      ],
    );
  }
}