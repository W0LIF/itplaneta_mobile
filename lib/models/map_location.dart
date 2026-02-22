import 'package:flutter/material.dart';

enum LocationType { parking, mfc, event }

class MapLocation {
  final String id;
  final LocationType type;
  final String name;
  final double x; // процент от ширины (0-100)
  final double y; // процент от высоты (0-100)
  final MapLocationInfo info;

  MapLocation({
    required this.id,
    required this.type,
    required this.name,
    required this.x,
    required this.y,
    required this.info,
  });
}

class MapLocationInfo {
  final String? status;
  final String? queue;
  final String? hours;
  final String? distance;

  MapLocationInfo({
    this.status,
    this.queue,
    this.hours,
    this.distance,
  });
}

// Расширение для получения иконки и цвета по типу
extension LocationTypeExtension on LocationType {
  IconData get icon {
    switch (this) {
      case LocationType.parking:
        return Icons.local_parking;
      case LocationType.mfc:
        return Icons.business;
      case LocationType.event:
        return Icons.calendar_today;
    }
  }

  Color get startColor {
    switch (this) {
      case LocationType.parking:
        return const Color(0xFF00F0FF);
      case LocationType.mfc:
        return const Color(0xFFAA00FF);
      case LocationType.event:
        return const Color(0xFFFF1A6B);
    }
  }

  Color get endColor {
    switch (this) {
      case LocationType.parking:
        return const Color(0xFF0088AA);
      case LocationType.mfc:
        return const Color(0xFF7700BB);
      case LocationType.event:
        return const Color(0xFFAA0044);
    }
  }

  String get displayName {
    switch (this) {
      case LocationType.parking:
        return 'Парковка';
      case LocationType.mfc:
        return 'МФЦ';
      case LocationType.event:
        return 'Событие';
    }
  }

  String get iconEmoji {
    switch (this) {
      case LocationType.parking:
        return '🅿️';
      case LocationType.mfc:
        return '🏢';
      case LocationType.event:
        return '🎭';
    }
  }
}