class AppConstants {
  static const String appName = 'MindJournal AI';
  static const String appTagline = 'Your journal. Your mind. Understood.';

  static const List<String> moods = [
    'Happy',
    'Sad',
    'Angry',
    'Anxious',
    'Calm',
    'Fear',
    'Stress',
    'Excited',
    'Hopeful',
    'Lonely',
    'Neutral',
  ];

  static const String privacyPolicyText =
      'MindJournal AI stores all of your journal entries locally on your '
      'device using encrypted local storage. Entries are only sent to the '
      'analysis server to detect mood, and are never sold or shared with '
      'third parties. You can export or permanently delete your data at '
      'any time from Settings.';

  static const String aboutText =
      'MindJournal AI is a mental wellness companion that uses AI-assisted '
      'mood analysis to help you understand emotional patterns in your '
      'daily journaling. Built as a final-year engineering project '
      'combining Flutter, Node.js, and generative AI.';
}
