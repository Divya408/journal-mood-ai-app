const express = require('express');
const router = express.Router();
const {
  fetchHistory,
  createEntry,
  editEntry,
  removeEntry,
} = require('../controllers/historyController');

// GET /api/history
router.get('/history', fetchHistory);

// POST /api/save
router.post('/save', createEntry);

// PUT /api/update/:id
router.put('/update/:id', editEntry);

// DELETE /api/delete/:id
router.delete('/delete/:id', removeEntry);

module.exports = router;
