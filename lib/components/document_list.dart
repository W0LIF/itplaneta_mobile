import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DocumentList extends StatelessWidget {
  final List<String> documents;

  const DocumentList({
    super.key,
    required this.documents,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.description,
              color: AppColors.vibrantPurple,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'Документы:',
              style: TextStyle(
                color: AppColors.lightGray,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...documents.map((doc) => Padding(
          padding: const EdgeInsets.only(left: 28, bottom: 4),
          child: Text(
            '• $doc',
            style: const TextStyle(color: AppColors.white),
          ),
        )),
      ],
    );
  }
}