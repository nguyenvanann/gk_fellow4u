const jwt = require("jsonwebtoken");

module.exports = (req, res, next) => {
  let token = req.header("Authorization");

  if (!token) return res.status(401).json({ msg: "No token" });

  if (token.startsWith("Bearer ")) {
    token = token.slice(7);
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // ✅ FIX: set cả dạng string lẫn object
    // tripController dùng req.user._id
    // các controller cũ dùng req.user (string)
    req.user = decoded.id;        // string → dùng cho controller cũ
    req.userId = decoded.id;      // alias rõ ràng

    next();
  } catch {
    res.status(401).json({ msg: "Invalid token" });
  }
};