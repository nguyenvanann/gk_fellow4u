const authMiddleware    = require('../middleware/authMiddleware');
const Chat    = require('../models/Chat');
const Trip    = require('../models/Trip');

// ── Helper: format giờ ──
function _formatTime(date) {
  if (!date) return '';
  const d = new Date(date);
  let h = d.getHours();
  const m = String(d.getMinutes()).padStart(2, '0');
  const ampm = h >= 12 ? 'PM' : 'AM';
  h = h % 12 || 12;
  return `${h}:${m} ${ampm}`;
}

// ════════════════════════════════════════
// GET /api/chats   [Cần token]
// Lấy danh sách tất cả cuộc hội thoại của user
// (mỗi trip là 1 cuộc hội thoại, lấy tin nhắn cuối)
// ════════════════════════════════════════
const getAllChats = async (req, res) => {
  try {
    // Lấy tất cả trip của user
    const trips = await Trip.find({ user: req.user._id })
      .populate('tour')
      .populate('guide')
      .sort({ updatedAt: -1 });

    // Với mỗi trip, tìm tin nhắn cuối cùng
    const conversations = await Promise.all(
      trips.map(async (trip) => {
        const lastChat = await Chat.findOne({ trip: trip._id })
          .sort({ createdAt: -1 })
          .populate('sender', 'name avatar');

        return {
          tripId:    trip._id,
          name:      trip.guide?.name || trip.tour?.title || 'Trip Chat',
          avatar:    trip.guide?.image || 'https://i.pravatar.cc/100',
          isGuide:   !!trip.guide,
          isOnline:  false,
          lastMsg:   lastChat?.message || 'Chưa có tin nhắn',
          time:      lastChat
            ? _formatTime(lastChat.createdAt)
            : '',
          unread:    0,
        };
      })
    );

    return res.json(conversations);
  } catch (err) {
    console.error('Get chats error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// GET /api/chats/:tripId   [Cần token]
// Lấy tất cả tin nhắn của một trip
// ════════════════════════════════════════
const getChat = async (req, res) => {
  try {
    // Kiểm tra trip thuộc về user
    const trip = await Trip.findOne({
      _id:  req.params.tripId,
      user: req.user._id,
    });

    if (!trip)
      return res.status(404).json({ msg: 'Không tìm thấy chuyến đi' });

    const messages = await Chat.find({ trip: req.params.tripId })
      .sort({ createdAt: 1 })
      .populate('sender', 'name avatar');

    // Format lại để khớp với ChatMessage.fromJson() của Flutter
    const result = messages.map((m) => ({
      _id:     m._id,
      trip:    m.trip,
      sender:  m.sender?._id || m.sender,
      message: m.message,
      time:    _formatTime(m.createdAt),
    }));

    return res.json(result);
  } catch (err) {
    console.error('Get chat by trip error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// POST /api/chats/:tripId   [Cần token]
// Body: { message }
// Gửi tin nhắn mới
// ════════════════════════════════════════
const sendChat = async (req, res) => {
  try {
    const { message } = req.body;

    if (!message || message.trim() === '')
      return res.status(400).json({ msg: 'Tin nhắn không được để trống' });

    // Kiểm tra trip tồn tại và thuộc về user
    const trip = await Trip.findOne({
      _id:  req.params.tripId,
      user: req.user._id,
    });

    if (!trip)
      return res.status(404).json({ msg: 'Không tìm thấy chuyến đi' });

    const now = new Date();

    const chat = new Chat({
      trip:    req.params.tripId,
      sender:  req.user._id,
      message: message.trim(),
      time:    _formatTime(now),
    });

    await chat.save();

    // Trả về format khớp với ChatMessage.fromJson()
    return res.status(201).json({
      _id:     chat._id,
      trip:    chat.trip,
      sender:  chat.sender,
      message: chat.message,
      time:    chat.time,
    });
  } catch (err) {
    console.error('Send message error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

module.exports = {
  getAllChats,
  getChat,
  sendChat
};