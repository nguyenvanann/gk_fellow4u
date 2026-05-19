const router = require("express").Router();
const ctrl = require("../controllers/chatController");
const auth = require("../middleware/authMiddleware");

router.get("/:tripId", auth, ctrl.getChat);
// ✅ THÊM MỚI: Gửi tin nhắn (cần đăng nhập)
router.post("/:tripId", auth, ctrl.sendChat);

module.exports = router;
