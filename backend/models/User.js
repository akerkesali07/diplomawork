const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    password: { type: String, required: true, minlength: 6 },
    avatarUrl: { type: String, default: '' },
    role: { type: String, enum: ['student', 'instructor', 'admin'], default: 'student' },
    enrolledCourseIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Course' }],
    completedCourseIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Course' }],
    bookmarkedCourseIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Course' }],
    totalPoints: { type: Number, default: 0 },
    streak: { type: Number, default: 0 },
  },
  { timestamps: true }
);

userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

userSchema.methods.comparePassword = function (candidate) {
  return bcrypt.compare(candidate, this.password);
};

userSchema.methods.toPublicJSON = function () {
  return {
    id: this._id,
    name: this.name,
    email: this.email,
    avatarUrl: this.avatarUrl,
    role: this.role,
    enrolledCourseIds: this.enrolledCourseIds,
    completedCourseIds: this.completedCourseIds,
    bookmarkedCourseIds: this.bookmarkedCourseIds,
    totalPoints: this.totalPoints,
    streak: this.streak,
    joinedDate: this.createdAt,
  };
};

module.exports = mongoose.model('User', userSchema);
