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
              Icons.description_outlined,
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
        ...documents.map((doc) => ListTile(
              title: Text(
                doc,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.lightGray,
              ),
              onTap: () {
                // Действие при нажатии на документ
              },
              contentPadding: const EdgeInsets.only(left: 28.0, right: 16.0),
              dense: true,
              visualDensity: VisualDensity.compact,
            )),
      ],
    );
  }
}
