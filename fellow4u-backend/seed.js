const mongoose = require("mongoose");
require("dotenv").config();

const Guide = require("./models/Guide");

const seedGuides = async () => {
  try {
    await mongoose.connect(process.env.MONGO_URI);

    // Xóa dữ liệu cũ
    await Guide.deleteMany();

    // Thêm guide mới
    const guides = await Guide.insertMany([
      {
        name: "Nguyễn Văn A",
        phone: "0901234567",
        avatar: "https://i.pravatar.cc/150?img=1",
        experience: "5 năm kinh nghiệm"
      },
      {
        name: "Trần Thị B",
        phone: "0912345678",
        avatar: "https://i.pravatar.cc/150?img=2",
        experience: "3 năm dẫn tour"
      }
    ]);

    console.log("✅ Seed guide thành công:", guides);
    process.exit();
  } catch (err) {
    console.error(err);
    process.exit(1);
  }
};

seedGuides();