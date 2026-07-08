class JournalEntry {
  final String id;
  final String text;
  final String mood;
  final double confidence;
  final String explanation;
  final String recommendation;
  final String quote;
  final String affirmation;
  final DateTime timestamp;

  JournalEntry({
    required this.id,
    required this.text,
    required this.mood,
    required this.confidence,
    required this.explanation,
    required this.recommendation,
    required this.quote,
    required this.affirmation,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'mood': mood,
      'confidence': confidence,
      'explanation': explanation,
      'recommendation': recommendation,
      'quote': quote,
      'affirmation': affirmation,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory JournalEntry.fromMap(Map<dynamic, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String,
      text: map['text'] as String,
      mood: map['mood'] as String,
      confidence: (map['confidence'] as num).toDouble(),
      explanation: map['explanation'] as String,
      recommendation: map['recommendation'] as String,
      quote: map['quote'] as String,
      affirmation: map['affirmation'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  JournalEntry copyWith({
    String? text,
    String? mood,
    double? confidence,
    String? explanation,
    String? recommendation,
    String? quote,
    String? affirmation,
  }) {
    return JournalEntry(
      id: id,
      text: text ?? this.text,
      mood: mood ?? this.mood,
      confidence: confidence ?? this.confidence,
      explanation: explanation ?? this.explanation,
      recommendation: recommendation ?? this.recommendation,
      quote: quote ?? this.quote,
      affirmation: affirmation ?? this.affirmation,
      timestamp: timestamp,
    );
  }
}
