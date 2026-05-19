const mongoose = require('mongoose');

const ChatSchema = new mongoose.Schema(
  {
    trip:    { type: mongoose.Schema.Types.ObjectId, ref: 'Trip', required: true },
    sender:  { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    message: { type: String, required: true, trim: true },
    time:    { type: String, default: '' }, // vd: "10:30 AM"
  },
  { timestamps: true }
);

module.exports = mongoose.model('Chat', ChatSchema);