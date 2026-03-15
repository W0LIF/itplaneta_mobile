import 'package:flutter/material.dart';

class DemoFeature {
  final IconData icon;
  final String title;
  final String description;
  final bool available;
  final VoidCallback action;

  DemoFeature({
    required this.icon,
    required this.title,
    required this.description,
    required this.available,
    required this.action,
  });
}