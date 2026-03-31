import 'dart:io';

class Story {
  final String? topic;
  final String content;
  final File? image;
  final DateTime timestamp;

  Story({
    this.topic,
    required this.content,
    this.image,
    required this.timestamp,
  });
}
