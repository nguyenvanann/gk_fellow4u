const mongoose = require("mongoose");

// Mỗi "conversation" được xác định bởi cặp (userId, guideId)
// hoặc (tripId) — dùng conversationKey để gom nhóm
const messageSchema = new mongoose.Schema(
  {
    conversationKey: { type: String, required: true, index: true },
    // "user:<userId>:guide:<guideId>"  hoặc  "trip:<tripId>"
    sender: { type: String, required: true },   // userId hoặc guideId
    senderName: { type: String, default: "" },
    text: { type: String, required: true },
    isRead: { type: Boolean, default: false },
  },
  { timestamps: true }
);

module.exports = mongoose.model("Message", messageSchema);