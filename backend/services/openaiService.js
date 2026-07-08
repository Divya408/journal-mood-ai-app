const axios = require('axios');
const { analyzeLocal } = require('./localMoodService');

const MOODS = [
  'Happy', 'Sad', 'Angry', 'Anxious', 'Calm', 'Fear',
  'Stress', 'Excited', 'Hopeful', 'Lonely', 'Neutral',
];

/**
 * Calls OpenAI to analyze the journal text and returns a structured
 * mood result. If no API key is configured, or the call fails for any
 * reason, this automatically falls back to the local rule-based
 * detector so the caller always gets a valid response and the app
 * never crashes.
 */
async function analyzeWithAI(text) {
  const apiKey = process.env.OPENAI_API_KEY;

  if (!apiKey) {
    return analyzeLocal(text);
  }

  try {
    const model = process.env.OPENAI_MODEL || 'gpt-4o-mini';
    const systemPrompt =
      'You are a mental-health-aware mood analysis assistant. Analyze the ' +
      'user\'s journal entry and respond with ONLY a raw JSON object ' +
      '(no markdown, no code fences) with these exact keys: ' +
      `mood (one of: ${MOODS.join(', ')}), confidence (number 0 to 1), ` +
      'explanation (1-2 sentences on why), recommendation (1-2 sentences ' +
      'of supportive, practical advice), quote (a short motivational ' +
      'quote), affirmation (a short first-person affirmation), ' +
      'breathingExercise (a short breathing technique), ' +
      'meditationSuggestion (a short meditation idea), ' +
      'musicSuggestion (a short music/genre idea), ' +
      'dailyChallenge (one small actionable wellness task for today). ' +
      'Never give medical diagnoses. Be warm, concise, and supportive.';

    const response = await axios.post(
      'https://api.openai.com/v1/chat/completions',
      {
        model,
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: text },
        ],
        temperature: 0.7,
        max_tokens: 500,
      },
      {
        headers: {
          Authorization: `Bearer ${apiKey}`,
          'Content-Type': 'application/json',
        },
        timeout: 15000,
      }
    );

    const raw = response.data.choices[0].message.content.trim();
    const cleaned = raw.replace(/```json|```/g, '').trim();
    const parsed = JSON.parse(cleaned);

    return {
      mood: MOODS.includes(parsed.mood) ? parsed.mood : 'Neutral',
      confidence: typeof parsed.confidence === 'number' ? parsed.confidence : 0.7,
      explanation: parsed.explanation || '',
      recommendation: parsed.recommendation || '',
      quote: parsed.quote || '',
      affirmation: parsed.affirmation || '',
      breathingExercise: parsed.breathingExercise || '',
      meditationSuggestion: parsed.meditationSuggestion || '',
      musicSuggestion: parsed.musicSuggestion || '',
      dailyChallenge: parsed.dailyChallenge || '',
      source: 'openai',
    };
  } catch (err) {
    // Any failure (bad key, no internet, rate limit, parse error) ->
    // silently fall back so the demo never breaks.
    return analyzeLocal(text);
  }
}

module.exports = { analyzeWithAI };
