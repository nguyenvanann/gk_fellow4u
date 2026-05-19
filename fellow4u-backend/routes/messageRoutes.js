const router = require("express").Router();
const ctrl = require("../controllers/messageController");
const auth = require("../middleware/authMiddleware");

// Danh sách conversation của user
router.get("/conversations", auth, ctrl.getConversations);

// Tin nhắn với 1 guide cụ thể
router.get("/:guideId", auth, ctrl.getMessages);
router.post("/:guideId", auth, ctrl.sendMessage);
router.put("/:guideId/read", auth, ctrl.markRead);

module.exports = router;