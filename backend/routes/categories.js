const express = require('express');
const Category = require('../models/Category');
const Course = require('../models/Course');
const { requireAuth, requireRole } = require('../middleware/auth');

const router = express.Router();

router.get('/', async (req, res) => {
  const categories = await Category.find().sort({ name: 1 });
  const result = await Promise.all(
    categories.map(async (c) => {
      const count = await Course.countDocuments({ category: c.name });
      return { ...c.toObject(), courseCount: count };
    })
  );
  res.json(result);
});

router.post('/', requireAuth, requireRole('admin', 'instructor'), async (req, res) => {
  try {
    const cat = await Category.create(req.body);
    res.status(201).json(cat);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.patch('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const cat = await Category.findByIdAndUpdate(req.params.id, req.body, { new: true });
  if (!cat) return res.status(404).json({ error: 'Not found' });
  res.json(cat);
});

router.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const cat = await Category.findByIdAndDelete(req.params.id);
  if (!cat) return res.status(404).json({ error: 'Not found' });
  res.json({ ok: true });
});

module.exports = router;
