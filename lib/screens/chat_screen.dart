import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/guide.dart';
import 'chat_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final Color primary = const Color(0xFF00C9A7);
  final _searchController = TextEditingController();
  String _query = "";

  // Danh sách tất cả guide để hiển thị (tab "Guides")
  late Future<List<GuideModel>> _guidesFuture;

  @override
  void initState() {
    super.initState();
    // ── GET /api/guides ──
    _guidesFuture = ApiService.getGuides();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // ── Header ──
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Messages",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A2E)),
                ),
                SizedBox(height: 12),
                // Search bar
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    style: TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: "Tìm hướng dẫn viên...",
                      hintStyle:
                          TextStyle(color: Colors.grey[400], fontSize: 13),
                      prefixIcon: Icon(Icons.search,
                          color: Colors.grey[400], size: 18),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Guide list ──
          Expanded(
            child: FutureBuilder<List<GuideModel>>(
              future: _guidesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(color: primary));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: Colors.grey),
                        SizedBox(height: 12),
                        Text("Không thể tải danh sách.\nKiểm tra kết nối server.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey)),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => setState(
                              () => _guidesFuture = ApiService.getGuides()),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: primary),
                          child: Text("Thử lại",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                }

                final guides = snapshot.data ?? [];
                final filtered = _query.isEmpty
                    ? guides
                    : guides
                        .where((g) => g.name
                            .toLowerCase()
                            .contains(_query.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text("Không tìm thấy hướng dẫn viên",
                        style:
                            TextStyle(color: Colors.grey[400], fontSize: 14)),
                  );
                }

                return RefreshIndicator(
                  color: primary,
                  onRefresh: () async {
                    setState(
                        () => _guidesFuture = ApiService.getGuides());
                  },
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      return _GuideTile(
                        guide: filtered[i],
                        primary: primary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatDetailScreen(
                                guideId: filtered[i].id,
                                guideName: filtered[i].name,
                                guideAvatar: filtered[i].avatar,
                                isOnline: filtered[i].isOnline,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Guide tile trong danh sách chat
// ─────────────────────────────────────────
class _GuideTile extends StatelessWidget {
  final GuideModel guide;
  final Color primary;
  final VoidCallback onTap;

  const _GuideTile(
      {required this.guide, required this.primary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar + online dot
            Stack(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(guide.avatar),
                  radius: 26,
                ),
                if (guide.isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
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
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E)),
                      ),
                      SizedBox(width: 4),
                      // Badge "Guide"
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text("Guide",
                            style: TextStyle(
                                fontSize: 9,
                                color: primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    guide.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            // Rating
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Icon(Icons.star, size: 12, color: Colors.amber),
                    SizedBox(width: 2),
                    Text("${guide.rating}",
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
                SizedBox(height: 4),
                Icon(Icons.chevron_right, color: Colors.grey[300], size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}