const express = require('express');
const Certificate = require('../models/Certificate');
const Course = require('../models/Course');
const Progress = require('../models/Progress');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

router.get('/', requireAuth, async (req, res) => {
  const certs = await Certificate.find({ userId: req.user._id }).sort({ issuedDate: -1 });
  res.json(certs);
});

router.post('/issue/:courseId', requireAuth, async (req, res) => {
  const course = await Course.findById(req.params.courseId);
  if (!course) return res.status(404).json({ error: 'Course not found' });

  const progress = await Progress.findOne({ userId: req.user._id, courseId: course._id });
  if (!progress || progress.completedLessonIds.length < course.lessons.length) {
    return res.status(400).json({ error: 'Course not completed' });
  }

  const existing = await Certificate.findOne({ userId: req.user._id, courseId: course._id });
  if (existing) return res.json(existing);

  const number = `EDU-${new Date().getFullYear()}-${Math.floor(Math.random() * 9000 + 1000)}`;
  const cert = await Certificate.create({
    userId: req.user._id,
    courseId: course._id,
    courseTitle: course.title,
    userName: req.user.name,
    certificateNumber: number,
    grade: 90 + Math.floor(Math.random() * 10),
  });
  res.status(201).json(cert);
});

module.exports = router;
