// Local, fully offline keyword-based mood detector.
// Used whenever OpenAI is unavailable (no key, network failure, API error),
// so /analyze always returns a valid, useful response.

const moodKeywords = {
  Happy: ['happy', 'joy', 'great', 'awesome', 'wonderful', 'glad', 'smile', 'excellent', 'amazing', 'fantastic', 'delighted', 'fun', 'grateful', 'blessed', 'love', 'proud'],
  Sad: ['sad', 'down', 'depressed', 'cry', 'crying', 'upset', 'unhappy', 'heartbroken', 'miserable', 'grief', 'hurt', 'hopeless', 'empty'],
  Angry: ['angry', 'mad', 'furious', 'annoyed', 'irritated', 'rage', 'hate', 'frustrated', 'pissed', 'resentful'],
  Anxious: ['anxious', 'nervous', 'worry', 'worried', 'panic', 'overwhelmed', 'restless', 'uneasy', 'tense', 'on edge'],
  Calm: ['calm', 'peaceful', 'relaxed', 'serene', 'chill', 'tranquil', 'at ease', 'content', 'settled'],
  Fear: ['scared', 'afraid', 'fear', 'terrified', 'frightened', 'horror', 'threatened', 'dread'],
  Stress: ['stress', 'stressed', 'pressure', 'burnout', 'exhausted', 'deadline', 'overworked', 'busy', 'tired', 'no time'],
  Excited: ['excited', 'thrilled', 'pumped', "can't wait", 'looking forward', 'energetic', 'stoked', 'hyped'],
  Hopeful: ['hope', 'hopeful', 'optimistic', 'looking up', 'better days', 'confident', 'motivated', 'inspired'],
  Lonely: ['lonely', 'alone', 'isolated', 'no one', 'nobody', 'left out', 'disconnected', 'abandoned'],
};

const explanations = {
  Happy: 'Your words reflect positivity, warmth, and satisfaction with recent events.',
  Sad: 'Your journal carries a heavy, low-energy tone suggesting sadness or grief.',
  Angry: 'There are strong words of frustration or irritation in what you wrote.',
  Anxious: 'Your entry shows signs of worry, restlessness, and racing thoughts.',
  Calm: 'Your writing has a settled, peaceful, and balanced tone.',
  Fear: 'Your words suggest a sense of threat, dread, or being frightened.',
  Stress: 'Your entry points to pressure, overwhelm, or exhaustion from demands on you.',
  Excited: 'There is high energy and enthusiasm coming through in your writing.',
  Hopeful: 'Your journal shows optimism and a forward-looking, hopeful mindset.',
  Lonely: 'Your words hint at isolation or a lack of connection with others.',
  Neutral: 'Your entry is fairly balanced without strong emotional signals either way.',
};

const recommendations = {
  Happy: 'Savor this moment — write down what made today good so you can revisit it later.',
  Sad: 'Be gentle with yourself today. Consider reaching out to someone you trust, or take a slow walk outside.',
  Angry: 'Try a short pause before reacting — a 60-second breathing break can help release tension.',
  Anxious: 'Ground yourself with the 5-4-3-2-1 technique: name 5 things you see, 4 you feel, 3 you hear, 2 you smell, 1 you taste.',
  Calm: 'Great state to be in — this is a good time for reflection, planning, or light journaling.',
  Fear: 'Remind yourself you are safe right now. Slow, deep breaths can help calm your nervous system.',
  Stress: 'Break your tasks into smaller steps and take a 5-minute screen-free break.',
  Excited: 'Channel this energy into something creative or a task you have been putting off.',
  Hopeful: 'Hold onto this feeling — write down one small step toward the future you are hopeful about.',
  Lonely: 'Consider reaching out to a friend or family member today, even with a small message.',
  Neutral: 'A calm baseline is a great time to check in with your goals for the week.',
};

const quotes = [
  "You don't have to control your thoughts. You just have to stop letting them control you.",
  'This too shall pass.',
  'Progress, not perfection.',
  'You are allowed to be both a masterpiece and a work in progress.',
  'Healing is not linear.',
  'Your feelings are valid, and so is your peace.',
  'Small steps every day lead to big changes.',
];

const affirmations = [
  'I am doing my best, and that is enough.',
  'I am allowed to take up space and rest.',
  'My feelings are valid and temporary.',
  'I choose peace over worry today.',
  'I am proud of how far I have come.',
];

const breathingExercises = [
  'Box breathing: inhale 4s, hold 4s, exhale 4s, hold 4s. Repeat 4 times.',
  '4-7-8 breathing: inhale for 4s, hold for 7s, exhale slowly for 8s.',
  'Belly breathing: place a hand on your stomach, breathe so only that hand rises.',
];

const meditations = [
  '5-minute body scan meditation before bed.',
  '10-minute guided mindfulness meditation focusing on the breath.',
  'A short loving-kindness meditation directed at yourself.',
];

const musicSuggestions = [
  'Lo-fi instrumental playlist for focus and calm.',
  'Nature sounds — rain or ocean waves.',
  'Uplifting acoustic playlist to lift your mood.',
];

const dailyChallenges = [
  'Write down 3 things you are grateful for today.',
  'Step outside for 10 minutes of sunlight.',
  'Send a kind message to someone you care about.',
  'Drink a full glass of water right now.',
  'Stretch for 5 minutes before your next task.',
];

function pick(list) {
  return list[Math.floor(Math.random() * list.length)];
}

function analyzeLocal(text) {
  const lower = (text || '').toLowerCase();
  const scores = {};
  Object.keys(moodKeywords).forEach((mood) => (scores[mood] = 0));

  Object.entries(moodKeywords).forEach(([mood, keywords]) => {
    keywords.forEach((keyword) => {
      if (lower.includes(keyword)) {
        scores[mood] += 1;
      }
    });
  });

  let detectedMood = 'Neutral';
  let topScore = 0;
  Object.entries(scores).forEach(([mood, score]) => {
    if (score > topScore) {
      topScore = score;
      detectedMood = mood;
    }
  });

  const totalMatches = Object.values(scores).reduce((a, b) => a + b, 0);
  let confidence;
  if (totalMatches === 0) {
    confidence = 0.5;
  } else {
    confidence = Math.min(0.97, Math.max(0.5, 0.55 + (topScore / (totalMatches + 2)) * 0.4));
  }

  return {
    mood: detectedMood,
    confidence,
    explanation: explanations[detectedMood] || explanations.Neutral,
    recommendation: recommendations[detectedMood] || recommendations.Neutral,
    quote: pick(quotes),
    affirmation: pick(affirmations),
    breathingExercise: pick(breathingExercises),
    meditationSuggestion: pick(meditations),
    musicSuggestion: pick(musicSuggestions),
    dailyChallenge: pick(dailyChallenges),
    source: 'local-fallback',
  };
}

module.exports = { analyzeLocal };
