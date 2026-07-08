require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const analyzeRoute = require('./routes/analyze');
const historyRoutes = require('./routes/history');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(bodyParser.json());
app.use(express.json());

app.get('/', (req, res) => {
  res.status(200).json({
    message: 'Journal to Mental Health Insights Generator API is running.',
    endpoints: [
      'POST /api/analyze',
      'GET  /api/history',
      'POST /api/save',
      'PUT  /api/update/:id',
      'DELETE /api/delete/:id',
    ],
  });
});

app.use('/api/analyze', analyzeRoute);
app.use('/api', historyRoutes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Route not found.' });
});

// Global error handler — guarantees the server never crashes on
// an unexpected error and always returns JSON.
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Something went wrong on the server.' });
});

app.listen(PORT, () => {
  console.log(`Journal Mood AI backend running on http://localhost:${PORT}`);
  if (!process.env.OPENAI_API_KEY) {
    console.log('OPENAI_API_KEY not set — using local rule-based mood detector.');
  }
});

module.exports = app;
