import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/guide.dart';
import 'chat_detail_screen.dart';

class GuideSelectionScreen extends StatefulWidget {
  @override
  _GuideSelectionScreenState createState() => _GuideSelectionScreenState();
}

class _GuideSelectionScreenState extends State<GuideSelectionScreen> {
  final Color primaryColor = const Color(0xFF00C9A7);

  late Future<List<GuideModel>> _guidesFuture;
  String? _selectedGuideId;

  @override
  void initState() {
    super.initState();
    // ── GET /api/guides ──
    _guidesFuture = ApiService.getGuides();
  }

  void _confirmSelection(GuideModel guide) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Xác nhận chọn hướng dẫn viên",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(guide.avatar),
              radius: 24,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(guide.name,
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text("${guide.rating} ⭐ · ${guide.reviews} reviews",
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Huỷ", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context); // đóng dialog

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Đã chọn hướng dẫn viên: ${guide.name} ✅"),
                  backgroundColor: primaryColor,
                ),
              );

              // Mở chat với guide vừa chọn
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatDetailScreen(
                    guideId: guide.id,
                    guideName: guide.name,
                    guideAvatar: guide.avatar,
                    isOnline: guide.isOnline,
                  ),
                ),
              );
            },
            child: Text("Xác nhận",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
        title: Text(
          "Chọn Hướng Dẫn Viên",
          style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<GuideModel>>(
        future: _guidesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(color: primaryColor));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text("Không thể tải danh sách guide.\nKiểm tra kết nối server.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        setState(() => _guidesFuture = ApiService.getGuides()),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor),
                    child: Text("Thử lại",
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          final guides = snapshot.data ?? [];

          if (guides.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_search, size: 60, color: Colors.grey[300]),
                  SizedBox(height: 12),
                  Text("Chưa có hướng dẫn viên nào",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: guides.length,
                  itemBuilder: (context, index) =>
                      _buildGuideCard(guides[index]),
                ),
              ),
              if (_selectedGuideId != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final selected = guides.firstWhere(
                          (g) => g.id == _selectedGuideId,
                        );
                        _confirmSelection(selected);
                      },
                      child: Text(
                        "CONFIRM SELECTION",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGuideCard(GuideModel guide) {
    final isSelected = _selectedGuideId == guide.id;

    return GestureDetector(
      onTap: () => setState(() => _selectedGuideId = guide.id),
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? primaryColor.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(guide.avatar),
                  radius: 45,
                ),
                // Online indicator
                if (guide.isOnline)
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                // Star badge
                Positioned(
                  bottom: 0,
                  right: guide.isOnline ? 18 : 0,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    child: Icon(Icons.star, size: 12, color: Colors.orange),
                  ),
                ),
              ],
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        guide.name,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (guide.isOnline) ...[
                        SizedBox(width: 6),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text("Online",
                              style: TextStyle(
                                  fontSize: 9,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, size: 14, color: Colors.orange),
                      SizedBox(width: 4),
                      Text(
                        '${guide.rating} (${guide.reviews} reviews)',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    guide.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.language, size: 12, color: primaryColor),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          guide.languages,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.work_outline, size: 12, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(guide.experience,
                          style:
                              TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: primaryColor, size: 28),
          ],
        ),
      ),
    );
  }
}