const mongoose = require('mongoose');

const GuideSchema = new mongoose.Schema(
  {
    name:        { type: String, required: true, trim: true },
    image:       { type: String, default: '' },
    rating:      { type: Number, default: 0 },
    reviews:     { type: Number, default: 0 },
    experience:  { type: String, default: '' }, // vd: "5 years"
    languages:   { type: String, default: '' }, // vd: "English, Vietnamese"
    description: { type: String, default: '' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Guide', GuideSchema);