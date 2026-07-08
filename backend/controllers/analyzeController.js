const { analyzeWithAI } = require('../services/openaiService');

async function analyzeText(req, res) {
  try {
    const { text } = req.body;

    if (!text || typeof text !== 'string' || !text.trim()) {
      return res.status(400).json({ error: 'Field "text" is required.' });
    }

    const result = await analyzeWithAI(text.trim());
    return res.status(200).json(result);
  } catch (err) {
    // This should never happen since analyzeWithAI already has an
    // internal fallback, but guard anyway so the route never crashes.
    console.error('Unexpected error in analyzeText:', err);
    return res.status(500).json({
      mood: 'Neutral',
      confidence: 0.5,
      explanation: 'Could not analyze your entry right now, but here is a neutral check-in.',
      recommendation: 'Take a moment to breathe and try again shortly.',
      quote: 'This too shall pass.',
      affirmation: 'I am doing my best, and that is enough.',
      breathingExercise: 'Box breathing: inhale 4s, hold 4s, exhale 4s, hold 4s.',
      meditationSuggestion: '5-minute body scan meditation.',
      musicSuggestion: 'Calm instrumental playlist.',
      dailyChallenge: 'Drink a glass of water and stretch for a minute.',
      source: 'error-fallback',
    });
  }
}

module.exports = { analyzeText };
