import 'package:flutter/material.dart';
import '../models/message.dart';
import '../components/message_bubble.dart';
import '../components/bottom_nav.dart';
import '../theme/app_colors.dart';
import '../router.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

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

    // Initialize with sample messages
    _messages.addAll([
      Message(
        id: '1',
        type: MessageType.user,
        content: 'Как заменить права?',
      ),
      Message(
        id: '2',
        type: MessageType.assistant,
        content: 'Замена прав через Госуслуги или МФЦ. Госпошлина 2000₽, скидка 30% при оплате онлайн.',
        structured: StructuredData(
          title: 'Замена водительских прав',
          steps: [
            'Записаться в МФЦ или подать заявление на Госуслугах',
            'Оплатить госпошлину',
            'Прийти с паспортом и старыми правами',
            'Получить новые права через 30 минут',
          ],
          location: Location(
            name: 'МФЦ Октябрьский (ул. Советской Армии, 19)',
            distance: '5 мин пешком',
            available: 'есть на завтра в 15:30',
          ),
          documents: [
            'Паспорт РФ',
            'Старое водительское удостоверение',
            'Медицинская справка (форма 003-В/у)',
          ],
          links: ['Госуслуги', 'Запись в МФЦ', 'Образец заявления'],
        ),
      ),
    ]);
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

  void _handleSend() {
    if (_inputController.text.trim().isEmpty) return;

    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: MessageType.user,
      content: _inputController.text,
    );

    setState(() {
      _messages.add(newMessage);
      _inputController.clear();
    });

    _scrollToBottom();

    // Simulate AI response
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add(Message(
            id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
            type: MessageType.assistant,
            content: 'Я помогу вам с этим вопросом. Дайте мне секунду...',
          ));
        });
        _scrollToBottom();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Column(
        children: [
          _buildHeader(isDark),
          Expanded(
            child: _buildMessagesList(isSmallScreen),
          ),
          _buildInput(isDark),
          const BottomNav(),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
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
                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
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
                          const Text(
                            'онлайн • Самара',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 12,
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
      itemCount: _messages.length,
      itemBuilder: (context, index) {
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
                      decoration: InputDecoration(
                        hintText: 'Напишите сообщение...',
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
                    _sendButtonAnimation.forward();
                    HapticFeedback.lightImpact();
                  },
                  onTapUp: (_) => _sendButtonAnimation.reverse(),
                  onTapCancel: () => _sendButtonAnimation.reverse(),
                  onTap: _handleSend,
                  child: AnimatedBuilder(
                    animation: _sendButtonAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1 + _sendButtonAnimation.value * 0.1,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [AppColors.electricCyan, AppColors.vibrantPurple]
                                  : [const Color(0xFF0088DD), const Color(0xFF8800DD)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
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