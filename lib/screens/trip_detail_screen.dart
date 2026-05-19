import 'package:flutter/material.dart';
import '../models/trip_model.dart';

class TripDetailScreen extends StatefulWidget {
  // ✅ FIX: dùng TripModel thay vì TripItem
  final TripModel trip;
  const TripDetailScreen({required this.trip});

  @override
  _TripDetailScreenState createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final Color primary = const Color(0xFF00C9A7);

  // ✅ FIX: status dạng String từ API ("current", "next", "past", "cancelled")
  String get _status => widget.trip.status;

  String get _formattedDate {
    if (widget.trip.startDate == null) return 'N/A';
    final d = widget.trip.startDate!;
    return '${d.day}/${d.month}/${d.year}';
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Delete Trip",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Text(
          "Are you sure you want to delete this trip?",
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to list
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Trip deleted"),
                  backgroundColor: Colors.red[400],
                ),
              );
            },
            child: Text(
              "Delete Trip",
              style:
                  TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // ── Image header ──
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: _showDeleteDialog,
                child: Container(
                  margin: EdgeInsets.all(8),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline,
                          color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text("Delete",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  widget.trip.image.isNotEmpty
                      ? Image.network(
                          widget.trip.image,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) =>
                              progress == null
                                  ? child
                                  : Container(color: Colors.grey[200]),
                          errorBuilder: (_, __, ___) =>
                              Container(color: Colors.grey[300]),
                        )
                      : Container(color: Colors.grey[300]),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black45],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Trip title + status ──
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.trip.title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      _statusBadge(_status),
                    ],
                  ),

                  SizedBox(height: 10),

                  // ── Info row ──
                  if (widget.trip.location.isNotEmpty)
                    _infoRow(Icons.location_on_outlined, widget.trip.location),
                  SizedBox(height: 6),
                  _infoRow(Icons.calendar_today_outlined, _formattedDate),
                  SizedBox(height: 6),
                  _infoRow(Icons.people_outline,
                      "${widget.trip.members} travelers"),

                  SizedBox(height: 20),

                  // ── Payment box ──
                  _buildPaymentBox(),

                  SizedBox(height: 20),

                  // ── Guide section ──
                  _buildGuideSection(),

                  SizedBox(height: 20),

                  // ── Status-specific content ──
                  _buildStatusContent(),

                  SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom action button
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _statusBadge(String s) {
    Color color;
    String label;
    switch (s) {
      case 'current':
        color = primary;
        label = "CURRENT";
        break;
      case 'next':
        color = Color(0xFF3B82F6);
        label = "NEXT TRIP";
        break;
      case 'past':
        color = Colors.grey;
        label = "PAST";
        break;
      case 'cancelled':
        color = Colors.red;
        label = "CANCELLED";
        break;
      default:
        color = Colors.grey;
        label = s.toUpperCase();
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey[400]),
        SizedBox(width: 8),
        Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildPaymentBox() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Payment",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E)),
          ),
          SizedBox(height: 12),
          _payRow("Tour fee", "\$${widget.trip.price}"),
          _payRow("Guide fee", "\$50"),
          _payRow("Service fee", "\$10"),
          Divider(height: 20, color: Colors.grey[200]),
          _payRow("Total", "\$${widget.trip.price + 60}",
              bold: true, color: primary),
        ],
      ),
    );
  }

  Widget _payRow(String label, String value,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 13,
                  color: bold ? Color(0xFF1A1A2E) : Colors.grey[500],
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: color ?? Color(0xFF1A1A2E))),
        ],
      ),
    );
  }

  Widget _buildGuideSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.grey[200],
            backgroundImage: NetworkImage("https://i.pravatar.cc/100?img=10"),
            radius: 28,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Local Guide",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E)),
                ),
                SizedBox(height: 3),
                Text("Tour Guide",
                    style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(Icons.star, size: 13, color: Colors.amber),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              _iconBtn(Icons.chat_bubble_outline, primary),
              SizedBox(height: 8),
              _iconBtn(Icons.call_outlined, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 17, color: color),
    );
  }

  Widget _buildStatusContent() {
    switch (_status) {
      case 'next':
        return _buildOffersSection();
      case 'current':
        return _buildCurrentInfo();
      case 'past':
        return _buildReviewSection();
      case 'cancelled':
        return _buildCancelledInfo();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildOffersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Offers",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E))),
        SizedBox(height: 12),
        ...List.generate(
          2,
          (i) => Container(
            margin: EdgeInsets.only(bottom: 10),
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage:
                      NetworkImage("https://i.pravatar.cc/100?img=${i + 5}"),
                  radius: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        i == 0 ? "Tran Thi Lan" : "Yeo Jin",
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        "Available for your trip",
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                Text(
                  "\$${80 + i * 10}",
                  style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentInfo() {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: primary, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Your trip is currently in progress. Enjoy your adventure!",
              style: TextStyle(
                  fontSize: 13, color: Color(0xFF1A1A2E), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Leave a Review",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E))),
        SizedBox(height: 12),
        Row(
          children: List.generate(
            5,
            (i) => Icon(Icons.star_border, size: 30, color: Colors.amber),
          ),
        ),
        SizedBox(height: 10),
        TextField(
          maxLines: 3,
          style: TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: "Share your experience...",
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCancelledInfo() {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.cancel_outlined, color: Colors.red[400], size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "This trip has been cancelled. Contact support if you need help.",
              style: TextStyle(
                  fontSize: 13, color: Colors.grey[700], height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildBottomBar() {
    switch (_status) {
      case 'next':
        return _bottomBtn("CONFIRM & PAY", primary, () {
          Navigator.pop(context);
        });
      case 'past':
        return _bottomBtn("SUBMIT REVIEW", primary, () {});
      default:
        return null;
    }
  }

  Widget _bottomBtn(String label, Color color, VoidCallback onTap) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 28),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26)),
            elevation: 0,
          ),
          onPressed: onTap,
          child: Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8)),
        ),
      ),
    );
  }
}