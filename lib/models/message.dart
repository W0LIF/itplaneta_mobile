// models/message.dart
import 'package:flutter/material.dart';

enum MessageType {
  user,
  assistant,
}

class Location {
  final String name;
  final String distance;
  final String available;

  Location({
    required this.name,
    required this.distance,
    required this.available,
  });
}

class StructuredData {
  final String? title;
  final List<String>? steps;
  final Location? location;
  final List<String>? documents;
  final List<String>? links;

  StructuredData({
    this.title,
    this.steps,
    this.location,
    this.documents,
    this.links,
  });
}

class Message {
  final String id;
  final MessageType type;
  final String content;
  final StructuredData? structured;

  Message({
    required this.id,
    required this.type,
    required this.content,
    this.structured,
  });
}