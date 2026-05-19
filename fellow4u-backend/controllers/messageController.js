const Message = require("../models/Message");

// ── Tạo conversationKey nhất quán ──
// Luôn sort userId và guideId để  user:A:guide:B  ===  user:B:guide:A
const makeKey = (userId, guideId) => {
  const parts = [userId, guideId].sort();
  return `conv:${parts[0]}:${parts[1]}`;
};

// GET /api/messages/:guideId
// Lấy toàn bộ tin nhắn giữa user đang đăng nhập và một guide
exports.getMessages = async (req, res) => {
  try {
    const key = makeKey(req.user, req.params.guideId);
    const messages = await Message.find({ conversationKey: key }).sort({
      createdAt: 1,
    });
    res.json(messages);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// POST /api/messages/:guideId
// Body: { text }
// Gửi tin nhắn từ user đến guide
exports.sendMessage = async (req, res) => {
  try {
    const { text, senderName } = req.body;
    if (!text || !text.trim())
      return res.status(400).json({ msg: "Nội dung không được để trống" });

    const key = makeKey(req.user, req.params.guideId);
    const msg = await Message.create({
      conversationKey: key,
      sender: req.user,
      senderName: senderName || "User",
      text: text.trim(),
    });
    res.json(msg);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// GET /api/messages/conversations
// Lấy danh sách các conversation của user (lastMessage mỗi conversation)
exports.getConversations = async (req, res) => {
  try {
    // Tìm tất cả messages có sender = req.user
    const prefix = `conv:`;
    // Lấy distinct conversationKey liên quan tới user
    const keys = await Message.distinct("conversationKey", {
      $or: [
        { conversationKey: new RegExp(req.user) },
      ],
    });

    // Lấy lastMessage của mỗi key
    const conversations = await Promise.all(
      keys.map(async (key) => {
        const last = await Message.findOne({ conversationKey: key }).sort({
          createdAt: -1,
        });
        return { conversationKey: key, lastMessage: last };
      })
    );

    res.json(conversations);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// PUT /api/messages/:guideId/read
// Đánh dấu đã đọc tất cả tin nhắn của conversation
exports.markRead = async (req, res) => {
  try {
    const key = makeKey(req.user, req.params.guideId);
    await Message.updateMany(
      { conversationKey: key, sender: { $ne: req.user } },
      { $set: { isRead: true } }
    );
    res.json({ msg: "Marked as read" });
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};