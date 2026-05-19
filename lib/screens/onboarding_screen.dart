import 'package:flutter/material.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardData> _pages = [
    _OnboardData(
      title: "Find a local guide easily",
      subtitle:
          "With Fellow4U, you can find a local guide for any trip with access to places the way you want.",
      illustration: _IllustrationType.hiking,
    ),
    _OnboardData(
      title: "Many tours around the world",
      subtitle:
          "Learn about a journey during test of the existing and fascinating industry.",
      illustration: _IllustrationType.world,
    ),
    _OnboardData(
      title: "Create a trip and get offers",
      subtitle:
          "Fellow4U helps you save time and get attractive licensed local guides that suit your trip.",
      illustration: _IllustrationType.offers,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    }
  }

  void _skip() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              return _OnboardingPage(data: _pages[index]);
            },
          ),

          // Skip button
          Positioned(
            top: 55,
            right: 24,
            child: GestureDetector(
              onTap: _skip,
              child: Text(
                "Skip",
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 50,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Dots
                Row(
                  children: List.generate(_pages.length, (i) {
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.only(right: 6),
                      width: _currentPage == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == i
                            ? Color(0xFF00C9A7)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),

                // Next button
                GestureDetector(
                  onTap: _nextPage,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Color(0xFF00C9A7),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF00C9A7).withOpacity(0.4),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        )
                      ],
                    ),
                    child: Icon(
                      _currentPage == _pages.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _IllustrationType { hiking, world, offers }

class _OnboardData {
  final String title;
  final String subtitle;
  final _IllustrationType illustration;

  _OnboardData({
    required this.title,
    required this.subtitle,
    required this.illustration,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top illustration area
        Expanded(
          flex: 6,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color(0xFFE8FBF7),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: _buildIllustration(data.illustration),
          ),
        ),

        // Bottom text
        Expanded(
          flex: 4,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  data.subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[500],
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIllustration(_IllustrationType type) {
    IconData icon;
    Color color;
    String label;

    switch (type) {
      case _IllustrationType.hiking:
        icon = Icons.hiking;
        color = Color(0xFF00C9A7);
        label = "🧭";
        break;
      case _IllustrationType.world:
        icon = Icons.public;
        color = Color(0xFFFFC947);
        label = "🌍";
        break;
      case _IllustrationType.offers:
        icon = Icons.local_offer;
        color = Color(0xFF00C9A7);
        label = "🎒";
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(fontSize: 80),
              ),
            ),
          ),
          SizedBox(height: 16),
          // Decorative dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(color, 10),
              SizedBox(width: 6),
              _dot(color.withOpacity(0.4), 6),
              SizedBox(width: 6),
              _dot(color.withOpacity(0.2), 4),
            ],
          )
        ],
      ),
    );
  }

  Widget _dot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}