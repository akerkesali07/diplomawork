const mongoose = require('mongoose');

const categorySchema = new mongoose.Schema(
  {
    name: { type: String, required: true, unique: true, trim: true },
    iconCode: { type: Number, required: true }, // Icons codePoint
    color: { type: String, required: true }, // hex without #
    gradient1: { type: String, required: true },
    gradient2: { type: String, required: true },
    courseCount: { type: Number, default: 0 },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Category', categorySchema);
