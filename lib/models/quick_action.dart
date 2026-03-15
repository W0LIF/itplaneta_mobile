import 'package:flutter/material.dart';

class QuickAction {
  final IconData icon;
  final String label;
  final Color startColor;
  final Color endColor;
  final bool isActive;
  final bool hasAlert;
  final String? route;

  QuickAction({
    required this.icon,
    required this.label,
    required this.startColor,
    required this.endColor,
    this.isActive = false,
    this.hasAlert = false,
    this.route,
  });
}