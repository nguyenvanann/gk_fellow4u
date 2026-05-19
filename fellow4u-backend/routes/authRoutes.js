const router = require("express").Router();
const ctrl = require("../controllers/authController");
const auth = require("../middleware/authMiddleware");

router.post("/login", ctrl.login);
router.post("/register", ctrl.register);
router.post("/forgot-password", ctrl.forgotPassword);
router.put("/change-password", auth, ctrl.changePassword);   // ← MỚI

module.exports = router;