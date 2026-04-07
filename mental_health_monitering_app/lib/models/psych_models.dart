// psych_models.dart
// Data models for the psychiatric AI assistant

import 'package:intl/intl.dart';

class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.text,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() {
    return 'ChatMessage{role: $role, text: $text, timestamp: $timestamp}';
  }
}

class EmotionAnalysis {
  final String primaryEmotion;
  final double intensity; // 0.0 to 1.0
  final String insight;
  final Map<String, dynamic> breakdown; // Additional emotion details

  EmotionAnalysis({
    required this.primaryEmotion,
    required this.intensity,
    required this.insight,
    required this.breakdown,
  });

  @override
  String toString() {
    return 'EmotionAnalysis{primaryEmotion: $primaryEmotion, intensity: $intensity, insight: $insight, breakdown: $breakdown}';
  }
}

class StressAnalysis {
  final double level; // 1-10 scale
  final double score; // 0.0 to 1.0
  final List<String> triggers;
  final List<String> recommendations;

  StressAnalysis({
    required this.level,
    required this.score,
    required this.triggers,
    required this.recommendations,
  });

  @override
  String toString() {
    return 'StressAnalysis{level: $level, score: $score, triggers: $triggers, recommendations: $recommendations}';
  }
}

// Helper class for formatting timestamps
class TimeFormatter {
  static String formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      final formatter = DateFormat('MMM dd');
      return formatter.format(dateTime);
    }
  }
}