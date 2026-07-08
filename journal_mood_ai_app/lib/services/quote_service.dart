import 'dart:math';

class QuoteService {
  static final Random _random = Random();

  static const List<String> quotes = [
    'You don\'t have to control your thoughts. You just have to stop letting them control you.',
    'This too shall pass.',
    'Progress, not perfection.',
    'You are allowed to be both a masterpiece and a work in progress.',
    'Healing is not linear.',
    'Your feelings are valid, and so is your peace.',
    'Small steps every day lead to big changes.',
    'It is okay to rest. Rest is not quitting.',
    'You have survived 100% of your hardest days so far.',
    'Be gentle with yourself, you are doing the best you can.',
    'Not every day is good, but there is something good in every day.',
    'Storms don\'t last forever.',
    'You are stronger than you think.',
    'One small positive thought can change your whole day.',
    'Take a deep breath. You\'ve got this.',
  ];

  static const List<String> affirmations = [
    'I am doing my best, and that is enough.',
    'I am allowed to take up space and rest.',
    'My feelings are valid and temporary.',
    'I choose peace over worry today.',
    'I am proud of how far I have come.',
    'I trust myself to handle whatever comes my way.',
    'I am worthy of love and kindness, especially from myself.',
    'Today, I will be gentle with my mind and body.',
    'I release what I cannot control.',
    'I am growing every single day.',
  ];

  static const List<String> gratitudePrompts = [
    'What is one small thing that made you smile today?',
    'Who is someone you are grateful to have in your life?',
    'What is a skill or ability you are thankful for?',
    'What part of your daily routine do you enjoy the most?',
    'What is something about your body you are grateful for?',
  ];

  static String randomQuote() => quotes[_random.nextInt(quotes.length)];
  static String randomAffirmation() =>
      affirmations[_random.nextInt(affirmations.length)];
  static String randomGratitudePrompt() =>
      gratitudePrompts[_random.nextInt(gratitudePrompts.length)];

  static String dailyQuote() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return quotes[dayOfYear % quotes.length];
  }
}
