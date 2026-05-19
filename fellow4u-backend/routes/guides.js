const express = require('express');
const router  = express.Router();
const Guide   = require('../models/Guide');

// ════════════════════════════════════════
// GET /api/guides
// Lấy tất cả hướng dẫn viên
// ════════════════════════════════════════
router.get('/', async (req, res) => {
  try {
    const guides = await Guide.find().sort({ rating: -1 });
    return res.json(guides);
  } catch (err) {
    console.error('Get guides error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
});

// ════════════════════════════════════════
// GET /api/guides/:id
// Lấy chi tiết một hướng dẫn viên
// ════════════════════════════════════════
router.get('/:id', async (req, res) => {
  try {
    const guide = await Guide.findById(req.params.id);
    if (!guide)
      return res.status(404).json({ msg: 'Không tìm thấy hướng dẫn viên' });

    return res.json(guide);
  } catch (err) {
    console.error('Get guide error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
});

// ════════════════════════════════════════
// POST /api/guides  (seed / admin tạo guide)
// ════════════════════════════════════════
router.post('/', async (req, res) => {
  try {
    const guide = new Guide(req.body);
    await guide.save();
    return res.status(201).json(guide);
  } catch (err) {
    console.error('Create guide error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
});

module.exports = router;