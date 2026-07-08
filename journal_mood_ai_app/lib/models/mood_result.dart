import 'package:flutter/material.dart';

class MoodResult {
  final String mood;
  final double confidence;
  final String explanation;
  final String recommendation;
  final String quote;
  final String affirmation;
  final String breathingExercise;
  final String meditationSuggestion;
  final String musicSuggestion;
  final String dailyChallenge;

  MoodResult({
    required this.mood,
    required this.confidence,
    required this.explanation,
    required this.recommendation,
    required this.quote,
    required this.affirmation,
    required this.breathingExercise,
    required this.meditationSuggestion,
    required this.musicSuggestion,
    required this.dailyChallenge,
  });

  factory MoodResult.fromJson(Map<String, dynamic> json) {
    return MoodResult(
      mood: json['mood'] ?? 'Neutral',
      confidence: (json['confidence'] is num)
          ? (json['confidence'] as num).toDouble()
          : 0.5,
      explanation: json['explanation'] ?? '',
      recommendation: json['recommendation'] ?? '',
      quote: json['quote'] ?? '',
      affirmation: json['affirmation'] ?? '',
      breathingExercise: json['breathingExercise'] ?? '',
      meditationSuggestion: json['meditationSuggestion'] ?? '',
      musicSuggestion: json['musicSuggestion'] ?? '',
      dailyChallenge: json['dailyChallenge'] ?? '',
    );
  }

  static const Map<String, String> moodEmojis = {
    'Happy': '😊',
    'Sad': '😢',
    'Angry': '😠',
    'Anxious': '😰',
    'Calm': '😌',
    'Fear': '😨',
    'Stress': '😖',
    'Excited': '🤩',
    'Hopeful': '🌱',
    'Lonely': '🥺',
    'Neutral': '😐',
  };

  static const Map<String, Color> moodColors = {
    'Happy': Color(0xFFFFC107),
    'Sad': Color(0xFF5C6BC0),
    'Angry': Color(0xFFE53935),
    'Anxious': Color(0xFFFF7043),
    'Calm': Color(0xFF26C6DA),
    'Fear': Color(0xFF7E57C2),
    'Stress': Color(0xFFEF5350),
    'Excited': Color(0xFFFF4081),
    'Hopeful': Color(0xFF66BB6A),
    'Lonely': Color(0xFF78909C),
    'Neutral': Color(0xFF9E9E9E),
  };

  String get emoji => moodEmojis[mood] ?? '😐';
  Color get color => moodColors[mood] ?? const Color(0xFF9E9E9E);
}
