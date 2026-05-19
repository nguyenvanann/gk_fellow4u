import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'my_photos_screen.dart';
import 'my_journeys_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String email;
  const ProfileScreen({required this.email});

  final Color primary = const Color(0xFF00C9A7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header card ──
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        backgroundImage:
                            NetworkImage("https://i.pravatar.cc/150?img=47"),
                        radius: 36,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(Icons.edit,
                              color: Colors.white, size: 10),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Yeo Jin",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          email,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12),

            // ── My Photos ──
            _sectionHeader("My Photos", onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MyPhotosScreen()));
            }),
            Container(
              height: 100,
              color: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (_, i) => Container(
                  width: 80,
                  margin: EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: NetworkImage(
                          "https://picsum.photos/80/80?random=${i + 10}"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 12),

            // ── My Journeys ──
            _sectionHeader("My Journeys", onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MyJourneysScreen()));
            }),
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _journeyTile(
                    "https://picsum.photos/200/120?random=31",
                    "Travelling in Danang",
                    "Jan 30, 2020",
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  _journeyTile(
                    "https://picsum.photos/200/120?random=32",
                    "Korea in Tet Holiday",
                    "Feb 12, 2020",
                  ),
                ],
              ),
            ),

            SizedBox(height: 12),

            // ── Settings menu ──
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _menuItem(
                    icon: Icons.person_outline,
                    label: "Edit Profile",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => EditProfileScreen()),
                    ),
                  ),
                  _divider(),
                  _menuItem(
                    icon: Icons.lock_outline,
                    label: "Change Password",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ChangePasswordScreen()),
                    ),
                  ),
                  _divider(),
                  _menuItem(
                    icon: Icons.privacy_tip_outlined,
                    label: "Privacy & Security",
                    onTap: () {},
                  ),
                  _divider(),
                  _menuItem(
                    icon: Icons.help_outline,
                    label: "Help & Support",
                    onTap: () {},
                  ),
                  _divider(),
                  _menuItem(
                    icon: Icons.logout,
                    label: "Logout",
                    iconColor: Colors.red[400],
                    labelColor: Colors.red[400],
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onTap}) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          GestureDetector(
            onTap: onTap,
            child: Text("See all",
                style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xFF00C9A7),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _journeyTile(String img, String title, String date) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(img,
            width: 64, height: 50, fit: BoxFit.cover),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E))),
      subtitle: Text(date,
          style: TextStyle(fontSize: 11, color: Colors.grey[400])),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[300]),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
    Color? labelColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF00C9A7))
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  size: 18,
                  color: iconColor ?? const Color(0xFF00C9A7)),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? Color(0xFF1A1A2E),
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[300], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _divider() =>
      Divider(height: 1, indent: 66, color: Colors.grey[100]);
}