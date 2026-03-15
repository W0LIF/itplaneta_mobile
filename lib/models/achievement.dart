class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requirement;
  final AchievementType type;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int progress;
  final int maxProgress;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requirement,
    required this.type,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress = 0,
    this.maxProgress = 100,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '🏆',
      requirement: json['requirement'] ?? 0,
      type: AchievementType.values.firstWhere(
            (e) => e.toString() == 'AchievementType.${json['type']}',
        orElse: () => AchievementType.queries,
      ),
      isUnlocked: json['is_unlocked'] ?? false,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.parse(json['unlocked_at'])
          : null,
      progress: json['progress'] ?? 0,
      maxProgress: json['max_progress'] ?? 100,
    );
  }

  double get progressPercentage => progress / maxProgress;
}

enum AchievementType {
  queries,   // По количеству запросов
  streak,    // По дням подряд
  actions,   // По действиям
}