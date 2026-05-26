const express = require('express');
const Progress = require('../models/Progress');
const Course = require('../models/Course');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

router.get('/', requireAuth, async (req, res) => {
  const items = await Progress.find({ userId: req.user._id });
  res.json(items);
});

router.get('/:courseId', requireAuth, async (req, res) => {
  const item = await Progress.findOne({ userId: req.user._id, courseId: req.params.courseId });
  if (!item) {
    return res.json({
      courseId: req.params.courseId,
      completedLessonIds: [],
      overallProgress: 0,
    });
  }
  res.json(item);
});

router.post('/:courseId/complete-lesson/:lessonId', requireAuth, async (req, res) => {
  const { courseId, lessonId } = req.params;
  const course = await Course.findById(courseId);
  if (!course) return res.status(404).json({ error: 'Course not found' });

  let progress = await Progress.findOne({ userId: req.user._id, courseId });
  if (!progress) {
    progress = await Progress.create({
      userId: req.user._id,
      courseId,
      completedLessonIds: [lessonId],
    });
  } else if (!progress.completedLessonIds.some((id) => id.toString() === lessonId)) {
    progress.completedLessonIds.push(lessonId);
    progress.lastAccessed = new Date();
    await progress.save();
  }

  // Award points
  req.user.totalPoints = (req.user.totalPoints || 0) + 10;

  // Mark course completed if all lessons done
  const total = course.lessons.length;
  if (total > 0 && progress.completedLessonIds.length >= total) {
    if (!req.user.completedCourseIds.some((id) => id.equals(course._id))) {
      req.user.completedCourseIds.push(course._id);
    }
  }
  await req.user.save();

  res.json({
    progress,
    overallProgress: total > 0 ? progress.completedLessonIds.length / total : 0,
  });
});

module.exports = router;
