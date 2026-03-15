import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/message.dart';
import '../theme/app_colors.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isUser;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * (isUser ? 0.8 : 0.85),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isUser
                  ? const Color(0xFF2A2A3C)
                  : null,
              gradient: isUser
                  ? null
                  : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.darkBlue.withValues(alpha: 0.8), // ИСПРАВЛЕНО
                  AppColors.vibrantPurple.withValues(alpha: 0.8), // ИСПРАВЛЕНО: darkPurple -> vibrantPurple
                ],
              ),
              borderRadius: BorderRadius.circular(24).copyWith(
                bottomLeft: isUser ? const Radius.circular(24) : const Radius.circular(8),
                bottomRight: isUser ? const Radius.circular(8) : const Radius.circular(24),
              ),
              border: isUser
                  ? null
                  : Border.all(
                color: AppColors.electricCyan.withValues(alpha: 0.3), // ИСПРАВЛЕНО
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2), // ИСПРАВЛЕНО
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: message.structured != null
                ? _buildStructuredContent(context)
                : Text(
              message.content,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStructuredContent(BuildContext context) {
    final structured = message.structured!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (structured.title != null)
          Text(
            structured.title!,
            style: const TextStyle(
              color: AppColors.electricCyan,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        const SizedBox(height: 16),

        // Краткий ответ
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Краткий ответ:',
              style: TextStyle(
                color: Color(0xFFB0B0C0),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message.content,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Пошаговая инструкция
        if (structured.steps != null && structured.steps!.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Пошаговая инструкция:',
                style: TextStyle(
                  color: Color(0xFFB0B0C0),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(structured.steps!.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.emerald,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Шаг ${index + 1}: ${structured.steps![index]}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        const SizedBox(height: 16),

        // Локация МФЦ
        if (structured.location != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cosmicBlack.withValues(alpha: 0.5), // ИСПРАВЛЕНО
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: AppColors.electricCyan,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Ближайший МФЦ:',
                      style: TextStyle(
                        color: Color(0xFFB0B0C0),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  structured.location!.name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '🚶 ${structured.location!.distance}',
                      style: const TextStyle(
                        color: Color(0xFFB0B0C0),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Запись: ${structured.location!.available}',
                      style: const TextStyle(
                        color: Color(0xFFB0B0C0),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    // TODO: Navigate to appointment booking
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.electricCyan,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Center(
                      child: Text(
                        'ЗАПИСАТЬСЯ',
                        style: TextStyle(
                          color: AppColors.cosmicBlack,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),

        // Документы
        if (structured.documents != null && structured.documents!.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.description,
                    color: AppColors.vibrantPurple,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Документы:',
                    style: TextStyle(
                      color: Color(0xFFB0B0C0),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...structured.documents!.map((doc) => Padding(
                padding: const EdgeInsets.only(left: 28, bottom: 4),
                child: Text(
                  '• $doc',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                  ),
                ),
              )),
            ],
          ),
        const SizedBox(height: 16),

        // Ссылки
        if (structured.links != null && structured.links!.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: structured.links!.map((link) => GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                // TODO: Handle link tap
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.electricCyan,
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      link,
                      style: const TextStyle(
                        color: AppColors.electricCyan,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.open_in_new,
                      color: AppColors.electricCyan,
                      size: 12,
                    ),
                  ],
                ),
              ),
            )).toList(),
          ),
      ],
    );
  }
}