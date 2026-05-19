import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/chat_message.dart';

// ─────────────────────────────────────────
// Chat Detail Screen — kết nối API thật
// Nhận guideId, guideName, guideAvatar, isOnline
// ─────────────────────────────────────────
class ChatDetailScreen extends StatefulWidget {
  final String guideId;
  final String guideName;
  final String guideAvatar;
  final bool isOnline;

  const ChatDetailScreen({
    required this.guideId,
    required this.guideName,
    required this.guideAvatar,
    required this.isOnline,
  });

  @override
  _ChatDetailScreenState createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final Color primary = const Color(0xFF00C9A7);
  final _msgController = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  List<ChatMessage> _messages = [];
  bool _isLoadingHistory = true;
  bool _isSending = false;

  // Tên của user hiện tại (lấy từ profile hoặc mặc định)
  String _myUserId = '';
  String _myName = 'Me';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoadingHistory = true);
    try {
      // ── GET /api/messages/:guideId ──
      final msgs = await ApiService.getMessages(widget.guideId);
      // Lấy profile để biết myUserId
      final profile = await ApiService.getProfile();

      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _myUserId = profile.id;
        _myName = profile.name;
        _isLoadingHistory = false;
      });

      // Đánh dấu đã đọc
      ApiService.markMessagesRead(widget.guideId);

      _scrollToBottom();
    } catch (_) {
      if (mounted) setState(() => _isLoadingHistory = false);
    }
  }

  Future<void> _send() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _isSending) return;

    _msgController.clear();
    setState(() => _isSending = true);

    try {
      // ── POST /api/messages/:guideId ──
      final newMsg = await ApiService.sendMessage(widget.guideId, text
      );
      if (!mounted) return;
      setState(() => _messages.add(newMsg));
      _scrollToBottom();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Không gửi được tin nhắn. Thử lại.")));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 150), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // ── Messages ──
          Expanded(
            child: _isLoadingHistory
                ? Center(child: CircularProgressIndicator(color: primary))
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline,
                                size: 60, color: Colors.grey[300]),
                            SizedBox(height: 12),
                            Text("Chưa có tin nhắn nào.\nBắt đầu trò chuyện!",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, i) {
                          final msg = _messages[i];
                          final isMe = msg.sender == _myUserId;
                          final showDate = i == 0 ||
                              !_isSameDay(
                                  _messages[i - 1].createdAt, msg.createdAt);
                          return Column(
                            children: [
                              if (showDate)
                                _dateDivider(_formatDate(msg.createdAt)),
                              _buildBubble(msg, isMe),
                            ],
                          );
                        },
                      ),
          ),

          // ── Input bar ──
          _buildInputBar(),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(widget.guideAvatar),
                radius: 18,
              ),
              if (widget.isOnline)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.guideName,
                style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontSize: 15,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                widget.isOnline ? "Online" : "Offline",
                style: TextStyle(
                    fontSize: 11,
                    color: widget.isOnline ? primary : Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, color: Colors.grey[400]),
          onPressed: _loadHistory,
          tooltip: "Tải lại",
        ),
        IconButton(
          icon: Icon(Icons.more_vert, color: Colors.grey[400]),
          onPressed: () {},
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (_isSameDay(d, now)) return "Hôm nay";
    if (_isSameDay(d, now.subtract(Duration(days: 1)))) return "Hôm qua";
    return "${d.day}/${d.month}/${d.year}";
  }

  Widget _dateDivider(String label) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey[300])),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ),
          Expanded(child: Divider(color: Colors.grey[300])),
        ],
      ),
    );
  }
Widget _buildBubble(ChatMessage msg, bool isMe) {
  return Align(
    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
    child: Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(
            bottom: 4,
            left: isMe ? 60 : 0,
            right: isMe ? 0 : 60,
          ),
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isMe ? primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            msg.text, // ✅ đúng field
            style: TextStyle(
              color: isMe ? Colors.white : Color(0xFF1A1A2E),
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 8, left: 2, right: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                msg.formatTime(), // ✅ dùng function
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
              if (isMe) ...[
                SizedBox(width: 4),
                Icon(
                  Icons.done, // ✅ bỏ isRead vì chưa có
                  size: 13,
                  color: Colors.grey[400],
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(12, 10, 12, 24),
      child: Row(
        children: [
          // Attach placeholder
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child:
                Icon(Icons.attach_file, color: Colors.grey[400], size: 20),
          ),
          SizedBox(width: 10),
          // Input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextField(
                controller: _msgController,
                style: TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: "Nhập tin nhắn...",
                  hintStyle:
                      TextStyle(color: Colors.grey[400], fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          SizedBox(width: 10),
          // Send button
          GestureDetector(
            onTap: _isSending ? null : _send,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _isSending ? Colors.grey[300] : primary,
                shape: BoxShape.circle,
              ),
              child: _isSending
                  ? Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Icon(Icons.send, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Voice Call Screen (giữ nguyên UI)
// ─────────────────────────────────────────
class VoiceCallScreen extends StatefulWidget {
  final String name;
  final String avatar;
  const VoiceCallScreen({required this.name, required this.avatar});

  @override
  _VoiceCallScreenState createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen>
    with SingleTickerProviderStateMixin {
  final Color primary = const Color(0xFF00C9A7);
  bool _muted = false;
  bool _speakerOn = false;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1A2E),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF00C9A7).withOpacity(0.3),
                  Color(0xFF1A1A2E),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Spacer(),
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) => Transform.scale(
                    scale: _pulse.value,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: primary.withOpacity(0.5), width: 3),
                      ),
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(widget.avatar),
                        radius: 50,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(widget.name,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text("Đang gọi...",
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.6), fontSize: 14)),
                Spacer(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _callBtn(
                        icon: _muted ? Icons.mic_off : Icons.mic,
                        label: _muted ? "Unmute" : "Mute",
                        color: _muted
                            ? Colors.white
                            : Colors.white.withOpacity(0.2),
                        iconColor:
                            _muted ? Color(0xFF1A1A2E) : Colors.white,
                        onTap: () => setState(() => _muted = !_muted),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: Colors.red[400],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.call_end,
                              color: Colors.white, size: 28),
                        ),
                      ),
                      _callBtn(
                        icon: _speakerOn
                            ? Icons.volume_up
                            : Icons.volume_down,
                        label: "Speaker",
                        color: _speakerOn
                            ? Colors.white
                            : Colors.white.withOpacity(0.2),
                        iconColor: _speakerOn
                            ? Color(0xFF1A1A2E)
                            : Colors.white,
                        onTap: () =>
                            setState(() => _speakerOn = !_speakerOn),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _callBtn({
    required IconData icon,
    required String label,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          SizedBox(height: 6),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6), fontSize: 11)),
        ],
      ),
    );
  }
}