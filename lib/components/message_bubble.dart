import 'package:flutter/material.dart';
import '../models/message.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'location_card.dart';
import 'document_list.dart';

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
                  : AppColors.darkBlue.withOpacity(0.8),
              borderRadius: BorderRadius.circular(24).copyWith(
                topLeft: isUser ? const Radius.circular(24) : const Radius.circular(8),
                topRight: isUser ? const Radius.circular(8) : const Radius.circular(24),
              ),
              border: isUser
                  ? null
                  : Border.all(color: AppColors.electricCyan.withOpacity(0.3)),
              boxShadow: isUser ? null : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: message.structured != null
                ? _buildStructuredContent(context)
                : Text(
              message.content,
              style: const TextStyle(color: AppColors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStructuredContent(BuildContext context) {
    final data = message.structured!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.title != null)
          Text(
            data.title!,
            style: const TextStyle(
              color: AppColors.electricCyan,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

        const SizedBox(height: 20),

        // Brief answer
        const Text(
          'Краткий ответ:',
          style: TextStyle(
            color: AppColors.lightGray,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message.content,
          style: const TextStyle(color: AppColors.white),
        ),

        const SizedBox(height: 20),

        // Steps
        if (data.steps != null) ...[
          const Text(
            'Пошаговая инструкция:',
            style: TextStyle(
              color: AppColors.lightGray,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          ...data.steps!.asMap().entries.map(_buildStep),
        ],

        const SizedBox(height: 20),

        // Location card
        if (data.location != null)
          LocationCard(location: data.location!),

        const SizedBox(height: 20),

        // Documents
        if (data.documents != null)
          DocumentList(documents: data.documents!),

        const SizedBox(height: 20),

        // Links
        if (data.links != null)
          _buildLinks(data.links!),
      ],
    );
  }

  Widget _buildStep(MapEntry<int, String> entry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppColors.emerald,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Шаг ${entry.key + 1}: ${entry.value}',
              style: const TextStyle(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinks(List<String> links) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: links.map((link) => Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.electricCyan),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            foregroundColor: AppColors.electricCyan,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(link),
              const SizedBox(width: 4),
              const Icon(Icons.open_in_new, size: 12),
            ],
          ),
        ),
      )).toList(),
    );
  }
}