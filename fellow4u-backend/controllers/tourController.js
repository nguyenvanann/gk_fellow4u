const Tour    = require('../models/Tour');

// ════════════════════════════════════════
// GET /api/tours
// Lấy tất cả tour
// ════════════════════════════════════════
const getTours = async (req, res) => {
  try {
    const tours = await Tour.find().sort({ createdAt: -1 });
    return res.json(tours);
  } catch (err) {
    console.error('Get tours error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// GET /api/tours/:id
// Lấy chi tiết một tour
// ════════════════════════════════════════
const getTourById = async (req, res) => {
  try {
    const tour = await Tour.findById(req.params.id);
    if (!tour)
      return res.status(404).json({ msg: 'Không tìm thấy tour' });

    return res.json(tour);
  } catch (err) {
    console.error('Get tour by id error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// POST /api/tours  (seed / admin tạo tour)
// Body: { title, description, location, price, image, rating, duration }
// ════════════════════════════════════════
const createTour = async (req, res) => {
  try {
    const tour = new Tour(req.body);
    await tour.save();
    return res.status(201).json(tour);
  } catch (err) {
    console.error('Create tour error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

module.exports = {
  getTours,
  getTourById,
  createTour
};