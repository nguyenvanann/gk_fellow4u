import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/trip_model.dart';
import 'create_trip_screen.dart';

class MyTripsScreen extends StatefulWidget {
  @override
  _MyTripsScreenState createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<TripModel>> _tripsFuture;
  final Color primary = const Color(0xFF00C9A7);

  final List<String> _tabLabels = ["Current", "Next", "Past", "Cancelled"];
  // Map index tab → giá trị status trong DB
  final List<String> _statusKeys = ["current", "next", "past", "cancelled"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tripsFuture = ApiService.getMyTrips();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _tripsFuture = ApiService.getMyTrips();
    });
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
            padding: EdgeInsets.fromLTRB(20, 50, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("My Trips",
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                TabBar(
                  controller: _tabController,
                  labelColor: primary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: primary,
                  tabs:
                      _tabLabels.map((l) => Tab(text: l)).toList(),
                ),
              ],
            ),
          ),

          // ── Trip List ──
          Expanded(
            child: FutureBuilder<List<TripModel>>(
              future: _tripsFuture,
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
                        Text(
                          "Không thể tải chuyến đi.\nKiểm tra kết nối server.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _reload,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: primary),
                          child: Text("Thử lại",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                }

                final allTrips = snapshot.data ?? [];

                // ── DEBUG: in ra console để kiểm tra ──
                debugPrint("Total trips from API: ${allTrips.length}");
                for (var t in allTrips) {
                  debugPrint("  Trip: ${t.title} | status: ${t.status}");
                }

                return TabBarView(
                  controller: _tabController,
                  children: List.generate(4, (i) {
                    // ✅ FIX: filter đúng theo status
                    final tabTrips = allTrips
                        .where((t) => t.status == _statusKeys[i])
                        .toList();
                    return _buildTripList(tabTrips);
                  }),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CreateTripScreen()),
        ).then((_) => _reload()),
        backgroundColor: primary,
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("New Trip", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildTripList(List<TripModel> trips) {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.luggage_outlined, size: 60, color: Colors.grey[300]),
            SizedBox(height: 12),
            Text("No trips here", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (_, i) => _buildTripCard(trips[i]),
    );
  }

  Widget _buildTripCard(TripModel trip) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(16)),
            child: trip.image.isNotEmpty
                ? Image.network(trip.image,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        height: 140,
                        color: Colors.grey[200],
                        child: Icon(Icons.image,
                            size: 48, color: Colors.grey)))
                : Container(
                    height: 140,
                    color: Colors.grey[200],
                    child: Icon(Icons.image, size: 48, color: Colors.grey)),
          ),
          Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor(trip.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    trip.status.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(trip.status),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 6),
                Text(trip.title,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.location_on_outlined,
                      size: 14, color: Colors.grey),
                  SizedBox(width: 4),
                  Text(trip.location,
                      style:
                          TextStyle(color: Colors.grey, fontSize: 13)),
                ]),
                SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.people_outline, size: 14, color: primary),
                  SizedBox(width: 4),
                  Text("${trip.members} traveler(s)",
                      style: TextStyle(fontSize: 13)),
                  Spacer(),
                  if (trip.startDate != null)
                    Text(
                      "${trip.startDate!.day}/${trip.startDate!.month}/${trip.startDate!.year}",
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'current':
        return primary;
      case 'next':
        return Color(0xFF3B82F6);
      case 'past':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}