const Guide = require("../models/Guide");

// GET /api/guides  — Lấy danh sách tất cả hướng dẫn viên
exports.getGuides = async (req, res) => {
  try {
    const guides = await Guide.find();
    res.json(guides);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// GET /api/guides/:id  — Lấy chi tiết một guide
exports.getGuideById = async (req, res) => {
  try {
    const guide = await Guide.findById(req.params.id);
    if (!guide) return res.status(404).json({ msg: "Guide not found" });
    res.json(guide);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// POST /api/guides  — Tạo guide mới (dùng để seed data)
exports.createGuide = async (req, res) => {
  try {
    const guide = await Guide.create(req.body);
    res.json(guide);
  } catch (err) {
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};