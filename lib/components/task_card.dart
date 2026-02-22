import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'glass_card.dart';
import 'neo_button.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final int index;
  final VoidCallback? onAction;

  const TaskCard({
    super.key,
    required this.task,
    required this.index,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + index * 100),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [task.status.startColor, task.status.endColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      task.status == TaskStatus.active
                          ? task.icon
                          : task.status.icon,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Title and deadline
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (task.deadline != null)
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: AppColors.microText,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.deadline!,
                              style: TextStyle(
                                color: _getDeadlineColor(),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Progress bar
            if (task.progress != null && task.status == TaskStatus.active)
              _buildProgressBar(),

            // Detail text
            if (task.detail != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  task.detail!,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            const SizedBox(height: 8),

            // Action button
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Color _getDeadlineColor() {
    switch (task.status) {
      case TaskStatus.overdue:
        return const Color(0xFFFF1A6B);
      case TaskStatus.completed:
        return const Color(0xFF00E676);
      default:
        return AppColors.lightGray;
    }
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A3C),
            borderRadius: BorderRadius.circular(4),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: task.progress! / 100),
            duration: const Duration(seconds: 1),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Container(
                width: MediaQuery.of(context).size.width * value,
                height: 8,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00F0FF), Color(0xFFAA00FF)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        if (task.currentStep != null)
          Text(
            task.currentStep!,
            style: const TextStyle(
              color: AppColors.lightGray,
              fontSize: 14,
            ),
          ),
      ],
    );
  }

  Widget _buildActionButton() {
    switch (task.status) {
      case TaskStatus.overdue:
        return NeoButton(
          onPressed: onAction,
          variant: NeoButtonVariant.primary,
          size: NeoButtonSize.md,
          width: double.infinity,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('⚠️ '),
              Text('ОПЛАТИТЬ СЕЙЧАС'),
            ],
          ),
        );

      case TaskStatus.active:
        return NeoButton(
          onPressed: onAction,
          variant: NeoButtonVariant.primary,
          size: NeoButtonSize.md,
          width: double.infinity,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('👇 '),
              Text('ПРОДОЛЖИТЬ'),
            ],
          ),
        );

      case TaskStatus.completed:
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.white.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(32),
          ),
          child: TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.lightGray,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.visibility, size: 16),
                SizedBox(width: 8),
                Text('ПОСМОТРЕТЬ ИСТОРИЮ'),
              ],
            ),
          ),
        );
    }
  }
}