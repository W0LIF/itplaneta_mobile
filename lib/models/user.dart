class User {
  final String id;
  final String email;
  final String? name;
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;
  final int queryCount;
  final int streakDays;
  final Map<String, dynamic>? achievements;

  User({
    required this.id,
    required this.email,
    this.name,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
    this.queryCount = 0,
    this.streakDays = 0,
    this.achievements,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'],
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      queryCount: json['query_count'] ?? 0,
      streakDays: json['streak_days'] ?? 0,
      achievements: json['achievements'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'query_count': queryCount,
      'streak_days': streakDays,
      'achievements': achievements,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? avatarUrl,
    DateTime? createdAt,
    int? queryCount,
    int? streakDays,
    Map<String, dynamic>? achievements,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      queryCount: queryCount ?? this.queryCount,
      streakDays: streakDays ?? this.streakDays,
      achievements: achievements ?? this.achievements,
    );
  }
}