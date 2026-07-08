import 'dart:math';
import '../models/mood_result.dart';
import 'quote_service.dart';

/// Local, fully offline, keyword-based mood detector.
/// Used automatically when the backend/OpenAI is unreachable, so the
/// app always returns a meaningful result and never crashes.
class MoodDetectorService {
  static final Random _random = Random();

  static const Map<String, List<String>> _moodKeywords = {
    'Happy': [
      'happy', 'joy', 'great', 'awesome', 'wonderful', 'glad', 'smile',
      'excellent', 'good day', 'amazing', 'fantastic', 'delighted', 'fun',
      'grateful', 'blessed', 'love', 'proud'
    ],
    'Sad': [
      'sad', 'down', 'depressed', 'cry', 'crying', 'upset', 'unhappy',
      'heartbroken', 'miserable', 'grief', 'hurt', 'hopeless', 'empty'
    ],
    'Angry': [
      'angry', 'mad', 'furious', 'annoyed', 'irritated', 'rage', 'hate',
      'frustrated', 'pissed', 'resentful'
    ],
    'Anxious': [
      'anxious', 'nervous', 'worry', 'worried', 'panic', 'overwhelmed',
      'restless', 'uneasy', 'tense', 'on edge'
    ],
    'Calm': [
      'calm', 'peaceful', 'relaxed', 'serene', 'chill', 'tranquil',
      'at ease', 'content', 'settled'
    ],
    'Fear': [
      'scared', 'afraid', 'fear', 'terrified', 'frightened', 'horror',
      'threatened', 'dread'
    ],
    'Stress': [
      'stress', 'stressed', 'pressure', 'burnout', 'exhausted', 'deadline',
      'overworked', 'busy', 'tired', 'no time'
    ],
    'Excited': [
      'excited', 'thrilled', 'pumped', 'can\'t wait', 'looking forward',
      'energetic', 'stoked', 'hyped'
    ],
    'Hopeful': [
      'hope', 'hopeful', 'optimistic', 'looking up', 'better days',
      'confident', 'motivated', 'inspired'
    ],
    'Lonely': [
      'lonely', 'alone', 'isolated', 'no one', 'nobody', 'left out',
      'disconnected', 'abandoned'
    ],
  };

  static const Map<String, String> _explanations = {
    'Happy':
        'Your words reflect positivity, warmth, and satisfaction with recent events.',
    'Sad':
        'Your journal carries a heavy, low-energy tone suggesting sadness or grief.',
    'Angry':
        'There are strong words of frustration or irritation in what you wrote.',
    'Anxious':
        'Your entry shows signs of worry, restlessness, and racing thoughts.',
    'Calm':
        'Your writing has a settled, peaceful, and balanced tone.',
    'Fear':
        'Your words suggest a sense of threat, dread, or being frightened.',
    'Stress':
        'Your entry points to pressure, overwhelm, or exhaustion from demands on you.',
    'Excited':
        'There is high energy and enthusiasm coming through in your writing.',
    'Hopeful':
        'Your journal shows optimism and a forward-looking, hopeful mindset.',
    'Lonely':
        'Your words hint at isolation or a lack of connection with others.',
    'Neutral':
        'Your entry is fairly balanced without strong emotional signals either way.',
  };

  static const Map<String, String> _recommendations = {
    'Happy':
        'Savor this moment — write down what made today good so you can revisit it later.',
    'Sad':
        'Be gentle with yourself today. Consider reaching out to someone you trust, or take a slow walk outside.',
    'Angry':
        'Try a short pause before reacting — a 60-second breathing break can help release tension.',
    'Anxious':
        'Ground yourself with the 5-4-3-2-1 technique: name 5 things you see, 4 you feel, 3 you hear, 2 you smell, 1 you taste.',
    'Calm':
        'Great state to be in — this is a good time for reflection, planning, or light journaling.',
    'Fear':
        'Remind yourself you are safe right now. Slow, deep breaths can help calm your nervous system.',
    'Stress':
        'Break your tasks into smaller steps and take a 5-minute screen-free break.',
    'Excited':
        'Channel this energy into something creative or a task you have been putting off.',
    'Hopeful':
        'Hold onto this feeling — write down one small step toward the future you are hopeful about.',
    'Lonely':
        'Consider reaching out to a friend or family member today, even with a small message.',
    'Neutral':
        'A calm baseline is a great time to check in with your goals for the week.',
  };

  static const List<String> _breathingExercises = [
    'Box breathing: inhale 4s, hold 4s, exhale 4s, hold 4s. Repeat 4 times.',
    '4-7-8 breathing: inhale for 4s, hold for 7s, exhale slowly for 8s.',
    'Belly breathing: place a hand on your stomach, breathe so only that hand rises.',
  ];

  static const List<String> _meditations = [
    '5-minute body scan meditation before bed.',
    '10-minute guided mindfulness meditation focusing on the breath.',
    'A short loving-kindness meditation directed at yourself.',
  ];

  static const List<String> _music = [
    'Lo-fi instrumental playlist for focus and calm.',
    'Nature sounds — rain or ocean waves.',
    'Uplifting acoustic playlist to lift your mood.',
  ];

  static const List<String> _challenges = [
    'Write down 3 things you are grateful for today.',
    'Step outside for 10 minutes of sunlight.',
    'Send a kind message to someone you care about.',
    'Drink a full glass of water right now.',
    'Stretch for 5 minutes before your next task.',
  ];

  static MoodResult analyze(String text) {
    final lower = text.toLowerCase();
    final Map<String, int> scores = {for (final m in _moodKeywords.keys) m: 0};

    for (final entry in _moodKeywords.entries) {
      for (final keyword in entry.value) {
        if (lower.contains(keyword)) {
          scores[entry.key] = (scores[entry.key] ?? 0) + 1;
        }
      }
    }

    String detectedMood = 'Neutral';
    int topScore = 0;
    scores.forEach((mood, score) {
      if (score > topScore) {
        topScore = score;
        detectedMood = mood;
      }
    });

    final totalMatches = scores.values.fold<int>(0, (a, b) => a + b);
    double confidence;
    if (totalMatches == 0) {
      confidence = 0.5;
    } else {
      confidence = (0.55 + (topScore / (totalMatches + 2)) * 0.4).clamp(0.5, 0.97);
    }

    return MoodResult(
      mood: detectedMood,
      confidence: confidence,
      explanation: _explanations[detectedMood] ?? _explanations['Neutral']!,
      recommendation: _recommendations[detectedMood] ?? _recommendations['Neutral']!,
      quote: QuoteService.randomQuote(),
      affirmation: QuoteService.randomAffirmation(),
      breathingExercise: _pick(_breathingExercises),
      meditationSuggestion: _pick(_meditations),
      musicSuggestion: _pick(_music),
      dailyChallenge: _pick(_challenges),
    );
  }

  static String _pick(List<String> list) => list[_random.nextInt(list.length)];
}
