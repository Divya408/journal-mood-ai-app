const {
  getHistory,
  saveEntry,
  updateEntry,
  deleteEntry,
} = require('../services/storageService');

function fetchHistory(req, res) {
  try {
    const entries = getHistory();
    return res.status(200).json({ entries });
  } catch (err) {
    console.error('Error fetching history:', err);
    return res.status(500).json({ error: 'Failed to fetch history.' });
  }
}

function createEntry(req, res) {
  try {
    const {
      text,
      mood,
      confidence,
      explanation,
      recommendation,
      quote,
      affirmation,
    } = req.body;

    if (!text || !mood) {
      return res.status(400).json({ error: 'Fields "text" and "mood" are required.' });
    }

    const entry = saveEntry({
      text,
      mood,
      confidence: confidence ?? 0.5,
      explanation: explanation ?? '',
      recommendation: recommendation ?? '',
      quote: quote ?? '',
      affirmation: affirmation ?? '',
    });

    return res.status(201).json({ entry });
  } catch (err) {
    console.error('Error saving entry:', err);
    return res.status(500).json({ error: 'Failed to save entry.' });
  }
}

function editEntry(req, res) {
  try {
    const { id } = req.params;
    const updated = updateEntry(id, req.body);
    if (!updated) {
      return res.status(404).json({ error: 'Entry not found.' });
    }
    return res.status(200).json({ entry: updated });
  } catch (err) {
    console.error('Error updating entry:', err);
    return res.status(500).json({ error: 'Failed to update entry.' });
  }
}

function removeEntry(req, res) {
  try {
    const { id } = req.params;
    const success = deleteEntry(id);
    if (!success) {
      return res.status(404).json({ error: 'Entry not found.' });
    }
    return res.status(200).json({ message: 'Entry deleted successfully.' });
  } catch (err) {
    console.error('Error deleting entry:', err);
    return res.status(500).json({ error: 'Failed to delete entry.' });
  }
}

module.exports = { fetchHistory, createEntry, editEntry, removeEntry };
