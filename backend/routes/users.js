const express = require('express');
const User = require('../models/User');
const Course = require('../models/Course');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

router.get('/me', requireAuth, (req, res) => {
  res.json(req.user.toPublicJSON());
});

router.patch('/me', requireAuth, async (req, res) => {
  const allowed = ['name', 'avatarUrl'];
  for (const key of allowed) {
    if (req.body[key] !== undefined) req.user[key] = req.body[key];
  }
  await req.user.save();
  res.json(req.user.toPublicJSON());
});

router.post('/me/enroll/:courseId', requireAuth, async (req, res) => {
  const course = await Course.findById(req.params.courseId);
  if (!course) return res.status(404).json({ error: 'Course not found' });

  const already = req.user.enrolledCourseIds.some((id) => id.equals(course._id));
  if (!already) {
    req.user.enrolledCourseIds.push(course._id);
    course.studentCount = (course.studentCount || 0) + 1;
    await Promise.all([req.user.save(), course.save()]);
  }
  res.json(req.user.toPublicJSON());
});

router.post('/me/bookmark/:courseId', requireAuth, async (req, res) => {
  const courseId = req.params.courseId;
  const idx = req.user.bookmarkedCourseIds.findIndex((id) => id.toString() === courseId);
  if (idx >= 0) {
    req.user.bookmarkedCourseIds.splice(idx, 1);
  } else {
    req.user.bookmarkedCourseIds.push(courseId);
  }
  await req.user.save();
  res.json({ bookmarked: idx < 0, bookmarks: req.user.bookmarkedCourseIds });
});

router.get('/leaderboard', async (req, res) => {
  const users = await User.find({})
    .sort({ totalPoints: -1 })
    .limit(20)
    .select('name totalPoints avatarUrl');
  const ranked = users.map((u, i) => ({
    rank: i + 1,
    userId: u._id,
    name: u.name,
    points: u.totalPoints,
    avatar: u.name ? u.name[0].toUpperCase() : '?',
  }));
  res.json(ranked);
});

module.exports = router;
