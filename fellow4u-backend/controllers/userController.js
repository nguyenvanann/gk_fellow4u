const bcrypt   = require('bcryptjs');
const authMiddleware     = require('../middleware/authMiddleware');
const User     = require('../models/User');

// ════════════════════════════════════════
// GET /api/users/me   [Cần token]
// Trả về thông tin user hiện tại
// ════════════════════════════════════════
const getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user)
      return res.status(404).json({ msg: 'Không tìm thấy người dùng' });

    return res.json(user);
  } catch (err) {
    console.error('Get profile error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// PUT /api/users/me   [Cần token]
// Body: { name, phone, avatar }
// Cập nhật thông tin profile
// ════════════════════════════════════════
const updateProfile = async (req, res) => {
  try {
    const { name, phone, avatar } = req.body;

    const updateFields = {};
    if (name   !== undefined) updateFields.name   = name;
    if (phone  !== undefined) updateFields.phone  = phone;
    if (avatar !== undefined) updateFields.avatar = avatar;

    const user = await User.findByIdAndUpdate(
      req.user.id,
      { $set: updateFields },
      { new: true }
    ).select('-password');

    if (!user)
      return res.status(404).json({ msg: 'Không tìm thấy người dùng' });

    return res.json(user);
  } catch (err) {
    console.error('Update profile error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

// ════════════════════════════════════════
// PUT /api/users/change-password   [Cần token]
// Body: { current_password, new_password }
// Đổi mật khẩu
// ════════════════════════════════════════
const changePassword = async (req, res) => {
  try {
    const { current_password, new_password } = req.body;

    if (!current_password || !new_password)
      return res.status(400).json({ msg: 'Vui lòng điền đầy đủ thông tin' });

    if (new_password.length < 8)
      return res.status(400).json({ msg: 'Mật khẩu mới phải có ít nhất 8 ký tự' });

    const user = await User.findById(req.user.id);
    if (!user)
      return res.status(404).json({ msg: 'Không tìm thấy người dùng' });

    // Kiểm tra mật khẩu hiện tại
    const isMatch = await bcrypt.compare(current_password, user.password);
    if (!isMatch)
      return res.status(400).json({ msg: 'Mật khẩu hiện tại không đúng' });

    // Hash mật khẩu mới
    const salt   = await bcrypt.genSalt(10);
    user.password = await bcrypt.hash(new_password, salt);
    await user.save();

    return res.json({ msg: 'Đổi mật khẩu thành công' });
  } catch (err) {
    console.error('Change password error:', err.message);
    return res.status(500).json({ msg: 'Lỗi server' });
  }
};

module.exports = {
  getProfile,
  updateProfile,
  changePassword
};
