const mongoose = require("mongoose");
const Trip = require("../models/Trip");

// CREATE TRIP
exports.createTrip = async (req, res) => {
  try {
    const { tourId, startDate, members, guideId } = req.body;

    if (!tourId || !startDate) {
      return res.status(400).json({
        msg: "Thiếu dữ liệu: cần tourId và startDate"
      });
    }

    if (!mongoose.Types.ObjectId.isValid(tourId)) {
      return res.status(400).json({ msg: "tourId không hợp lệ" });
    }

    // ✅ FIX: req.user là string ID (từ middleware), không phải object
    let trip = await Trip.create({
      user: req.user,
      tour: tourId,
      guide: guideId || null,
      start_date: startDate,
      members: members || 1
    });

    trip = await trip.populate("tour");

    res.status(201).json({
      msg: "Tạo trip thành công",
      data: trip
    });

  } catch (err) {
    console.error("createTrip error:", err.message);
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// GET MY TRIPS
exports.getMyTrips = async (req, res) => {
  try {
    // ✅ FIX: req.user là string ID
    const trips = await Trip.find({ user: req.user })
      .populate("tour", "title price image description location");

    res.json({
      msg: "Lấy danh sách trip thành công",
      count: trips.length,
      data: trips
    });

  } catch (err) {
    console.error("getMyTrips error:", err.message);
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// DELETE TRIP
exports.deleteTrip = async (req, res) => {
  try {
    const trip = await Trip.findOneAndDelete({
      _id: req.params.id,
      user: req.user
    });

    if (!trip) {
      return res.status(404).json({ msg: "Trip không tồn tại" });
    }

    res.json({ msg: "Xóa trip thành công" });

  } catch (err) {
    console.error("deleteTrip error:", err.message);
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};

// UPDATE STATUS
exports.updateTripStatus = async (req, res) => {
  try {
    const { status } = req.body;

    if (!status) {
      return res.status(400).json({ msg: "Thiếu status" });
    }

    let trip = await Trip.findOneAndUpdate(
      { _id: req.params.id, user: req.user },
      { status },
      { new: true }
    ).populate("tour", "title price image");

    if (!trip) {
      return res.status(404).json({ msg: "Trip không tồn tại" });
    }

    res.json({
      msg: "Cập nhật trạng thái thành công",
      data: trip
    });

  } catch (err) {
    console.error("updateTripStatus error:", err.message);
    res.status(500).json({ msg: "Lỗi server", error: err.message });
  }
};