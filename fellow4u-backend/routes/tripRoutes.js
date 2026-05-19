const router = require("express").Router();
const ctrl = require("../controllers/tripController");
const auth = require("../middleware/authMiddleware");

router.post("/", auth, ctrl.createTrip);
router.get("/my", auth, ctrl.getMyTrips);
router.delete("/:id", auth, ctrl.deleteTrip);          // ← MỚI
router.patch("/:id/status", auth, ctrl.updateTripStatus); // ← MỚI
module.exports = router;