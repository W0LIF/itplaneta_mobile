import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../components/message_bubble.dart';
import '../components/bottom_nav.dart';
import '../theme/app_colors.dart';
import '../router.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import '../providers/auth_provider.dart';
import '../services/achievement_service.dart';

class Chat extends StatefulWidget {
  const Chat({super.key});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> with TickerProviderStateMixin {
  final List<Message> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _sendButtonAnimation;
  late final AnimationController _pulseAnimation;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false; // Добавляем флаг авторизации

  @override
  void initState() {
    super.initState();

    _sendButtonAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _pulseAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Приветственное сообщение
    _messages.add(
      Message(
        id: 'welcome',
        type: MessageType.assistant,
        content: 'Здравствуйте! Я AI помощник города. Задайте мне любой вопрос о городских услугах, документах, мероприятиях или транспорте.',
        structured: StructuredData(
          title: 'Что я умею:',
          steps: [
            '🗺️ Найти МФЦ и госучреждения',
            '📄 Помочь с документами',
            '🎭 Рассказать о событиях',
            '🚗 Информация о транспорте',
            '🏠 Вопросы ЖКХ',
          ],
        ),
      ),
    );

    // Проверяем авторизацию пользователя
    _checkAuthStatus();
  }

  // Метод для проверки статуса авторизации
  void _checkAuthStatus() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isAuthenticated = authProvider.isAuthenticated;
    });
  }

  // Метод для возврата на нужный экран
  void _handleBack() {
    if (_isAuthenticated) {
      // Авторизован → на главный экран (hub)
      Navigator.pushReplacementNamed(context, AppRouter.hub);
    } else {
      // Не авторизован (демо-режим) → на демо-экран
      Navigator.pushReplacementNamed(context, '/demo');
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _sendButtonAnimation.dispose();
    _pulseAnimation.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _handleSend() async {
    if (_inputController.text.trim().isEmpty || _isLoading) return;

    final userMessage = _inputController.text;

    // Добавляем сообщение пользователя
    setState(() {
      _messages.add(Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: MessageType.user,
        content: userMessage,
      ));
      _inputController.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      // Отправляем запрос к боту через AchievementService
      final result = await achievementService.sendBotQuery(userMessage);

      if (mounted) {
        setState(() {
          // Добавляем ответ ассистента
          _messages.add(Message(
            id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
            type: MessageType.assistant,
            content: result['response'],
          ));
          _isLoading = false;
        });

        // Показываем уведомление о новых достижениях
        if (result['new_achievements'] != null && result['new_achievements'].isNotEmpty) {
          _showAchievementNotification(result['new_achievements']);
        }

        // Обновляем статистику в AuthProvider
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.loadUserData();

        // Обновляем статус авторизации
        _checkAuthStatus();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(Message(
            id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
            type: MessageType.assistant,
            content: 'Извините, произошла ошибка. Пожалуйста, попробуйте позже.',
          ));
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }

    _scrollToBottom();
  }

  void _showAchievementNotification(List achievements) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎉 Новое достижение!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            ...achievements.map((a) => Text('• ${a.title}')),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Column(
        children: [
          _buildHeader(isDark, authProvider),
          Expanded(
            child: _buildMessagesList(isSmallScreen),
          ),
          _buildInput(isDark),
          const BottomNav(),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, AuthProvider authProvider) {
    final stats = authProvider.stats;
    final queryCount = stats['query_count'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
          ),
        ),
        color: isDark ? const Color(0xFF1A1A2E).withOpacity(0.8) : Colors.white.withOpacity(0.8),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ИСПРАВЛЕНА КНОПКА НАЗАД
                GestureDetector(
                  onTap: _handleBack, // Используем новый метод
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A3C),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Stack(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome,
                          color: AppColors.cosmicBlack,
                          size: 20,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.electricCyan.withOpacity(0.3 * _pulseAnimation.value),
                                  blurRadius: 10 + (10 * _pulseAnimation.value),
                                  spreadRadius: 2 * _pulseAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Помощник',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      Row(
                        children: [
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.emerald.withOpacity(0.5 + 0.5 * _pulseAnimation.value),
                                  shape: BoxShape.circle,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'онлайн • Самара',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.vibrantPurple.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Запросов: $queryCount',
                              style: const TextStyle(
                                color: AppColors.vibrantPurple,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3C),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.more_vert,
                    color: AppColors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList(bool isSmallScreen) {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        // Показываем индикатор загрузки
        if (_isLoading && index == _messages.length) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.cosmicBlack),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3C),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Печатает...',
                    style: TextStyle(color: AppColors.microText),
                  ),
                ),
              ],
            ),
          );
        }

        final message = _messages[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: MessageBubble(
            message: message,
            isUser: message.type == MessageType.user,
          ),
        );
      },
    );
  }

  Widget _buildInput(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
          ),
        ),
        color: isDark ? const Color(0xFF1A1A2E).withOpacity(0.8) : Colors.white.withOpacity(0.8),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A3C),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: (_) => _handleSend(),
                      style: const TextStyle(color: AppColors.white),
                      enabled: !_isLoading,
                      decoration: InputDecoration(
                        hintText: _isLoading ? 'Подождите...' : 'Напишите сообщение...',
                        hintStyle: const TextStyle(color: AppColors.microText),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(32),
                          borderSide: BorderSide(
                            color: isDark ? AppColors.electricCyan : const Color(0xFF0088DD),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTapDown: (_) {
                    if (!_isLoading) {
                      _sendButtonAnimation.forward();
                      HapticFeedback.lightImpact();
                    }
                  },
                  onTapUp: (_) => _sendButtonAnimation.reverse(),
                  onTapCancel: () => _sendButtonAnimation.reverse(),
                  onTap: _handleSend,
                  child: AnimatedBuilder(
                    animation: _sendButtonAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1 + (_isLoading ? 0 : _sendButtonAnimation.value * 0.1),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isLoading
                                  ? [Colors.grey, Colors.grey]
                                  : (isDark
                                  ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                  : [const Color(0xFF0088DD), const Color(0xFF8800DD)]),
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: _isLoading
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : const Icon(
                              Icons.send,
                              color: AppColors.cosmicBlack,
                              size: 24,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}