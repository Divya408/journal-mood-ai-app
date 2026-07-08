const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const DATA_FILE = path.join(__dirname, '..', 'data', 'journals.json');

function ensureDataFile() {
  const dir = path.dirname(DATA_FILE);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  if (!fs.existsSync(DATA_FILE)) {
    fs.writeFileSync(DATA_FILE, JSON.stringify([]));
  }
}

function readAll() {
  ensureDataFile();
  const raw = fs.readFileSync(DATA_FILE, 'utf-8');
  try {
    return JSON.parse(raw);
  } catch (e) {
    return [];
  }
}

function writeAll(entries) {
  ensureDataFile();
  fs.writeFileSync(DATA_FILE, JSON.stringify(entries, null, 2));
}

function getHistory() {
  return readAll().sort(
    (a, b) => new Date(b.timestamp) - new Date(a.timestamp)
  );
}

function saveEntry({ text, mood, confidence, explanation, recommendation, quote, affirmation }) {
  const entries = readAll();
  const entry = {
    id: crypto.randomUUID(),
    text,
    mood,
    confidence,
    explanation,
    recommendation,
    quote,
    affirmation,
    timestamp: new Date().toISOString(),
  };
  entries.push(entry);
  writeAll(entries);
  return entry;
}

function updateEntry(id, updates) {
  const entries = readAll();
  const index = entries.findIndex((e) => e.id === id);
  if (index === -1) return null;
  entries[index] = { ...entries[index], ...updates };
  writeAll(entries);
  return entries[index];
}

function deleteEntry(id) {
  const entries = readAll();
  const filtered = entries.filter((e) => e.id !== id);
  writeAll(filtered);
  return filtered.length !== entries.length;
}

module.exports = { getHistory, saveEntry, updateEntry, deleteEntry };
