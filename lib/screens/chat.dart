import 'package:flutter/material.dart';
import '../models/message.dart';
import '../components/message_bubble.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../router.dart';
import 'dart:ui' as ui;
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

  @override
  void initState() {
    super.initState();

    _sendButtonAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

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
      setState(() {
        _messages.add(Message(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          type: MessageType.assistant,
          content: 'Я помогу вам с этим вопросом. Дайте мне секунду...',
        ));
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cosmicBlack,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _buildMessagesList(),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: AppColors.darkBlue.withOpacity(0.8),
            padding: const EdgeInsets.all(16),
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

                const SizedBox(width: 16),

                // Avatar
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.location_on,
                      color: AppColors.cosmicBlack,
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Цифровой помощник',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'онлайн • Самара',
                        style: TextStyle(
                          color: AppColors.emerald,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // More button
                const Icon(
                  Icons.more_vert,
                  color: AppColors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(24),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: MessageBubble(
              message: message,
              isUser: message.type == MessageType.user,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInput() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: AppColors.darkBlue.withOpacity(0.8),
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
                      decoration: const InputDecoration(
                        hintText: 'Напишите сообщение...',
                        hintStyle: TextStyle(color: AppColors.microText),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTapDown: (_) => _sendButtonAnimation.forward(),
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
                            gradient: const LinearGradient(
                              colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.electricCyan.withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: 0,
                              ),
                            ],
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