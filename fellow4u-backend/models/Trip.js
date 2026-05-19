const mongoose = require('mongoose');

const TripSchema = new mongoose.Schema(
  {
    user:       { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    tour:       { type: mongoose.Schema.Types.ObjectId, ref: 'Tour', required: true },
    guide:      { type: mongoose.Schema.Types.ObjectId, ref: 'Guide', default: null },
    start_date: { type: Date, required: true },
    members:    { type: Number, default: 1 },
    status:     { type: String, enum: ['current', 'next', 'past', 'cancelled'], default: 'next' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Trip', TripSchema);