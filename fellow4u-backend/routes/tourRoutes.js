const router = require("express").Router();
const ctrl = require("../controllers/tourController");

router.get("/", ctrl.getTours);
router.get("/:id", ctrl.getTourById);
// thêm vào tourRoutes.js (test thôi)
router.post("/", async (req, res) => {
  const Tour = require("../models/Tour");
  const tour = await Tour.create(req.body);
  res.json(tour);
});
module.exports = router;