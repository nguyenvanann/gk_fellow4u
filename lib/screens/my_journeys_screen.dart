import 'package:flutter/material.dart';
import 'create_trip_screen.dart';

class MyJourneysScreen extends StatelessWidget {
  final Color primary = const Color(0xFF00C9A7);

  final List<_JourneyItem> _journeys = [
    _JourneyItem(
      "https://picsum.photos/400/220?random=31",
      "Travelling in Danang",
      "Da Nang, Vietnam",
      "Jan 30 – Feb 2, 2020",
    ),
    _JourneyItem(
      "https://picsum.photos/400/220?random=32",
      "Korea in Tet Holiday",
      "Seoul, Korea",
      "Feb 10 – Feb 17, 2020",
    ),
    _JourneyItem(
      "https://picsum.photos/400/220?random=33",
      "Ha Long Bay",
      "Quang Ninh, Vietnam",
      "Dec 24 – Dec 26, 2019",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "My Journeys",
          style: TextStyle(
              color: Color(0xFF1A1A2E),
              fontSize: 17,
              fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CreateTripScreen()),
              );
            },
            icon: Icon(Icons.add, color: primary, size: 18),
            label: Text("Add New",
                style: TextStyle(
                    color: primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: _journeys.length,
        itemBuilder: (context, i) {
          final j = _journeys[i];
          return Container(
            margin: EdgeInsets.only(bottom: 16),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    color: Color(0xFF00C9A7),
                    child: Center(
                      child: Icon(Icons.image, size: 40, color: Colors.white30),
                    ),
                  ),
                ),
                // Info
                Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 13, color: primary),
                          SizedBox(width: 4),
                          Text(j.location,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[500])),
                          Spacer(),
                          Icon(Icons.calendar_today,
                              size: 12, color: Colors.grey[400]),
                          SizedBox(width: 4),
                          Text(j.dates,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[400])),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _JourneyItem {
  final String image, title, location, dates;
  _JourneyItem(this.image, this.title, this.location, this.dates);
}