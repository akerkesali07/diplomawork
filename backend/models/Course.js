const mongoose = require('mongoose');

const quizQuestionSchema = new mongoose.Schema(
  {
    question: { type: String, required: true },
    options: [{ type: String, required: true }],
    correctIndex: { type: Number, required: true },
    explanation: { type: String, default: '' },
  },
  { _id: true }
);

const lessonSchema = new mongoose.Schema(
  {
    title: { type: String, required: true },
    durationMinutes: { type: Number, required: true },
    type: {
      type: String,
      enum: ['video', 'article', 'quiz', 'assignment'],
      required: true,
    },
    orderIndex: { type: Number, required: true },
    content: { type: String, default: '' },
    videoUrl: { type: String, default: '' },
    quiz: [quizQuestionSchema],
  },
  { _id: true }
);

const courseSchema = new mongoose.Schema(
  {
    title: { type: String, required: true, trim: true },
    description: { type: String, default: '' },
    instructorName: { type: String, required: true },
    category: { type: String, required: true },
    rating: { type: Number, default: 0 },
    reviewCount: { type: Number, default: 0 },
    studentCount: { type: Number, default: 0 },
    totalDurationMinutes: { type: Number, default: 0 },
    level: {
      type: String,
      enum: ['beginner', 'intermediate', 'advanced'],
      default: 'beginner',
    },
    price: { type: Number, default: 0 },
    isFree: { type: Boolean, default: true },
    isFeatured: { type: Boolean, default: false },
    tags: [{ type: String }],
    lessons: [lessonSchema],
    gradientStart: { type: String, default: '#6C63FF' },
    gradientEnd: { type: String, default: '#4ECDC4' },
    icon: { type: String, default: '📚' },
  },
  { timestamps: true }
);

courseSchema.virtual('lessonCount').get(function () {
  return this.lessons ? this.lessons.length : 0;
});

courseSchema.set('toJSON', { virtuals: true });

module.exports = mongoose.model('Course', courseSchema);
