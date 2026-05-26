const express = require('express');
const Course = require('../models/Course');
const { requireAuth, requireRole } = require('../middleware/auth');

const router = express.Router();

router.get('/', async (req, res) => {
  const filter = {};
  if (req.query.category) filter.category = req.query.category;
  if (req.query.featured === 'true') filter.isFeatured = true;
  if (req.query.q) {
    const rx = new RegExp(req.query.q, 'i');
    filter.$or = [{ title: rx }, { description: rx }, { tags: rx }, { instructorName: rx }];
  }

  let query = Course.find(filter);
  if (req.query.sort === 'rating') query = query.sort({ rating: -1 });
  else if (req.query.sort === 'popular') query = query.sort({ studentCount: -1 });
  else query = query.sort({ createdAt: -1 });

  const courses = await query.lean({ virtuals: true });
  res.json(courses);
});

router.get('/:id', async (req, res) => {
  try {
    const course = await Course.findById(req.params.id).lean({ virtuals: true });
    if (!course) return res.status(404).json({ error: 'Not found' });
    res.json(course);
  } catch {
    res.status(400).json({ error: 'Invalid id' });
  }
});

router.post('/', requireAuth, requireRole('admin', 'instructor'), async (req, res) => {
  try {
    const course = await Course.create(req.body);
    res.status(201).json(course);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.patch('/:id', requireAuth, requireRole('admin', 'instructor'), async (req, res) => {
  const course = await Course.findByIdAndUpdate(req.params.id, req.body, { new: true });
  if (!course) return res.status(404).json({ error: 'Not found' });
  res.json(course);
});

router.delete('/:id', requireAuth, requireRole('admin'), async (req, res) => {
  const course = await Course.findByIdAndDelete(req.params.id);
  if (!course) return res.status(404).json({ error: 'Not found' });
  res.json({ ok: true });
});

module.exports = router;
