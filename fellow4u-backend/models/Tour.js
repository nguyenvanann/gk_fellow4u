const mongoose = require('mongoose');

const TourSchema = new mongoose.Schema(
  {
    title:       { type: String, required: true, trim: true },
    description: { type: String, default: '' },
    location:    { type: String, default: '' },
    price:       { type: Number, default: 0 },
    image:       { type: String, default: '' },
    rating:      { type: Number, default: 0 },
    duration:    { type: String, default: '' }, // vd: "3 ngày 2 đêm"
  },
  { timestamps: true }
);

module.exports = mongoose.model('Tour', TourSchema);