const router = require("express").Router();
const ctrl = require("../controllers/userController");
const auth = require("../middleware/authMiddleware");

router.get("/me", auth, ctrl.getProfile);
router.put("/me", auth, ctrl.updateProfile);

module.exports = router;