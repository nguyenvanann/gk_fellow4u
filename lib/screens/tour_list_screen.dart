import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/tour.dart';
import 'tour_detail_screen.dart';
class TourListScreen extends StatefulWidget {
  @override
  _TourListScreenState createState() => _TourListScreenState();
}

class _TourListScreenState extends State<TourListScreen> {
  late Future<List<Tour>> _toursFuture;
  final Color primary = const Color(0xFF00C9A7);

  @override
  void initState() {
    super.initState();
    _toursFuture = ApiService.getTours();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: FutureBuilder<List<Tour>>(
        future: _toursFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          final data = snapshot.data!;

          return CustomScrollView(
            slivers: [
              // ── Search Header ──
              SliverToBoxAdapter(child: _buildHeader()),

              // ── Top Journeys ──
              SliverToBoxAdapter(child: SizedBox(height: 20)),
              SliverToBoxAdapter(
                  child: _sectionTitle("Top Journeys", "SEE ALL")),
              SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _buildTopJourneys(data)),

              // ── Best Guides ──
              SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                  child: _sectionTitle("Best Guides", "SEE ALL")),
              SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _buildBestGuides()),

              // ── Top Experiences ──
              SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                  child: _sectionTitle("Top Experiences", "SEE ALL")),
              SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _buildTopExperiences()),

              // ── Featured Tours ──
              SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                  child: _sectionTitle("Featured Tours", "FOR MORE")),
              SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _buildFeaturedTours(data)),

              // ── Travel News ──
              SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                  child: _sectionTitle("Travel News", "GET MORE")),
              SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverToBoxAdapter(child: _buildTravelNews()),

              SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────
  // HEADER with search bar
  // ─────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Explore",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
          ),
          SizedBox(height: 12),
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              style: TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: "Hi, where do you want to explore?",
                hintStyle:
                    TextStyle(color: Colors.grey[400], fontSize: 13),
                prefixIcon:
                    Icon(Icons.search, color: Colors.grey[400], size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // Section title row
  // ─────────────────────────────────────────
  Widget _sectionTitle(String title, String action) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
          ),
          Text(
            action,
            style: TextStyle(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // Top Journeys – horizontal card list
  // ─────────────────────────────────────────
  Widget _buildTopJourneys(List<Tour> data) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: data.length > 5 ? 5 : data.length,
        itemBuilder: (context, i) {
          final tour = data[i];
          return GestureDetector(
            onTap: () => _goDetail(tour),
            child: Container(
              width: 150,
              margin: EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      tour.image ?? 'https://via.placeholder.com/150',
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) =>
                          progress == null
                              ? child
                              : Container(color: Colors.grey[200]),
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: Colors.grey[200], child: Icon(Icons.image, color: Colors.white)),
                    ),
                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.65),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    // Favorite icon
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.favorite_border,
                            size: 15, color: Colors.grey[600]),
                      ),
                    ),
                    // Info bottom
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tour.title ?? 'No title',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 10, color: Colors.white70),
                              SizedBox(width: 3),
                              Text(
                                "Jan 30, 2020",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 10),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            tour.price != null ? '\$${tour.price}' : 'N/A',
                            style: TextStyle(
                              color: primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────
  // Best Guides
  // ─────────────────────────────────────────
  Widget _buildBestGuides() {
    final guides = [
      _GuideData("https://i.pravatar.cc/100?img=10", "Tuan Tran",
          "Da Nang, Vietnam", 4.9),
      _GuideData("https://i.pravatar.cc/100?img=20", "Emmy",
          "Bangkok, Thailand", 4.8),
      _GuideData("https://i.pravatar.cc/100?img=30", "Linh Ha",
          "Saigon, Vietnam", 4.7),
      _GuideData("https://i.pravatar.cc/100?img=40", "Khai Thi",
          "Hoi An, Vietnam", 4.9),
    ];

    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: guides.length,
        itemBuilder: (context, i) {
          final g = guides[i];
          return Container(
            width: 120,
            margin: EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(g.avatar),
                      radius: 34,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: primary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(Icons.check,
                            color: Colors.white, size: 10),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  g.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star, size: 11, color: Colors.amber),
                    SizedBox(width: 2),
                    Text(
                      "${g.rating}",
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 3),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    g.location,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 9, color: Colors.grey[400]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────
  // Top Experiences
  // ─────────────────────────────────────────
  Widget _buildTopExperiences() {
    final exps = [
      _ExpData("https://picsum.photos/300/200?random=11",
          "2 hour Bicycle Tour", "Hanoi, Vietnam"),
      _ExpData("https://picsum.photos/300/200?random=22",
          "Rice at Stone Mill", "Da Nang, Vietnam"),
      _ExpData("https://picsum.photos/300/200?random=33",
          "Food Tour Night", "Ho Chi Minh"),
    ];

    return SizedBox(
      height: 155,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: exps.length,
        itemBuilder: (context, i) {
          final e = exps[i];
          return Container(
            width: 175,
            margin: EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              image: DecorationImage(
                image: NetworkImage(e.image),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black54],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "TOUR GUIDE",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.location_on,
                                size: 10, color: Colors.white70),
                            SizedBox(width: 2),
                            Text(
                              e.location,
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────
  // Featured Tours – vertical cards
  // ─────────────────────────────────────────
  Widget _buildFeaturedTours(List<Tour> data) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: data.map((tour) {
          return GestureDetector(
            onTap: () => _goDetail(tour),
            child: Container(
              margin: EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                    child: Image.network(
                      tour.image ?? 'https://via.placeholder.com/150',
                      width: 100,
                      height: 90,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) =>
                          progress == null
                              ? child
                              : Container(
                                  width: 100,
                                  height: 90,
                                  color: Colors.grey[200]),
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                              width: 100,
                              height: 90,
                              color: Colors.grey[200],
                              child: Icon(Icons.image, color: Colors.white)),
                    ),
                  ),
                  // Info
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Stars
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(Icons.star,
                                  size: 12, color: Colors.amber),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            tour.title ?? 'No title',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 11, color: Colors.grey[400]),
                              SizedBox(width: 4),
                              Text(
                                "Jan 30, 2020",
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[400]),
                              ),
                            ],
                          ),
                          SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.access_time,
                                  size: 11, color: Colors.grey[400]),
                              SizedBox(width: 4),
                              Text(
                                "3 days",
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Price + Favorite
                  Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.favorite_border,
                            size: 18, color: Colors.grey[400]),
                        SizedBox(height: 12),
                        Text(
                          tour.price != null ? '\$${tour.price}' : 'N/A',
                          style: TextStyle(
                            color: primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Travel News
  // ─────────────────────────────────────────
  Widget _buildTravelNews() {
    final news = [
      _NewsData(
          "https://picsum.photos/300/200?random=50",
          "New Destination in Danang City",
          "Feb 2, 2020"),
      _NewsData("https://picsum.photos/300/200?random=60",
          "\$1 Flight Ticket", "Jan 26, 2020"),
      _NewsData(
          "https://picsum.photos/300/200?random=70",
          "Visit Korea in Tet Holiday",
          "Jan 22, 2020"),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: news.map((n) {
          return Container(
            margin: EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Image.network(
                    n.image,
                    width: 90,
                    height: 78,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) =>
                        progress == null
                            ? child
                            : Container(
                                width: 90,
                                height: 78,
                                color: Colors.grey[200]),
                  ),
                ),
                // Text
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          n.date,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _goDetail(Tour tour) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TourDetailScreen(tour: tour)),
    );
  }
}

// ── Data helpers ──
class _GuideData {
  final String avatar, name, location;
  final double rating;
  _GuideData(this.avatar, this.name, this.location, this.rating);
}

class _ExpData {
  final String image, title, location;
  _ExpData(this.image, this.title, this.location);
}

class _NewsData {
  final String image, title, date;
  _NewsData(this.image, this.title, this.date);
}