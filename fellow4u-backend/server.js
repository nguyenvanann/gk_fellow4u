const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");
require("dotenv").config();

const app = express();

// ── Middleware ──
app.use(cors());
app.use(express.json());

// ── Routes (⚠️ SỬA CHUẨN TÊN FILE) ──
app.use("/api/auth", require("./routes/authRoutes"));
app.use("/api/users", require("./routes/userRoutes"));   
app.use("/api/tours", require("./routes/tourRoutes"));  
app.use("/api/trips", require("./routes/tripRoutes"));   
app.use("/api/chats", require("./routes/chatRoutes"));   
app.use("/api/guides", require("./routes/guides"));
app.use("/api/messages", require("./routes/messageRoutes"));
// ── Health check ──
app.get("/", (req, res) => {
  res.json({ msg: "Fellow4U API is running 🚀" });
});

// ── Connect MongoDB ──
const PORT = process.env.PORT || 5000;

mongoose
  .connect(process.env.MONGO_URI)
  .then(() => {
    console.log("✅ MongoDB connected");
    app.listen(PORT, () => {
      console.log(`🚀 Server running on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error("❌ MongoDB connection error:", err.message);
    process.exit(1);
  });