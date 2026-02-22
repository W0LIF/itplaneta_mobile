import 'package:flutter/material.dart';
import '../models/map_location.dart';
import '../theme/app_colors.dart';
import 'glass_card.dart';

class MapLocationCard extends StatelessWidget {
  final MapLocation location;
  final VoidCallback onClose;
  final VoidCallback onRoute;
  final VoidCallback? onBook;

  const MapLocationCard({
    super.key,
    required this.location,
    required this.onClose,
    required this.onRoute,
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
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
                    colors: [location.type.startColor, location.type.endColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    location.type.icon,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Title and type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${location.type.iconEmoji} ${location.type.displayName}',
                      style: const TextStyle(
                        color: AppColors.lightGray,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // Close button
              GestureDetector(
                onTap: onClose,
                child: const Icon(
                  Icons.close,
                  color: AppColors.microText,
                  size: 24,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Info grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.5,
            children: [
              if (location.info.status != null)
                _buildInfoItem(
                  icon: Icons.people,
                  iconColor: AppColors.emerald,
                  label: 'Загруженность',
                  value: location.info.status!,
                ),
              if (location.info.queue != null)
                _buildInfoItem(
                  icon: Icons.people,
                  iconColor: AppColors.electricCyan,
                  label: 'Очередь',
                  value: location.info.queue!,
                ),
              if (location.info.hours != null)
                _buildInfoItem(
                  icon: Icons.access_time,
                  iconColor: AppColors.vibrantPurple,
                  label: 'Время работы',
                  value: location.info.hours!,
                ),
              if (location.info.distance != null)
                _buildInfoItem(
                  icon: Icons.navigation,
                  iconColor: AppColors.electricCyan,
                  label: 'Расстояние',
                  value: location.info.distance!,
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'МАРШРУТ',
                  icon: Icons.navigation,
                  isPrimary: true,
                  onPressed: onRoute,
                ),
              ),
              if (location.type == LocationType.mfc) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    label: 'ЗАПИСАТЬСЯ',
                    icon: Icons.event,
                    isPrimary: false,
                    onPressed: onBook ?? () {},
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.microText,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onPressed,
  }) {
    if (isPrimary) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.electricCyan, AppColors.vibrantPurple],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.cosmicBlack,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.white),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
        ),
      );
    }
  }
}