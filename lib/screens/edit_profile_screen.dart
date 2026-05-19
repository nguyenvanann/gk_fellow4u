import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstNameController = TextEditingController(text: "Yeo");
  final _lastNameController = TextEditingController(text: "Jin");
  final _languageController = TextEditingController(text: "Vietnamese");
  final _emailController =
      TextEditingController(text: "yooji@gmail.com");
  final _phoneController = TextEditingController(text: "+84 912 345 678");
  bool _isLoading = false;

  final Color primary = const Color(0xFF00C9A7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Edit Profile",
          style: TextStyle(
              color: Color(0xFF1A1A2E),
              fontSize: 17,
              fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text("Done",
                style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar ──
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    backgroundImage:
                        NetworkImage("https://i.pravatar.cc/150?img=47"),
                    radius: 48,
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child:
                          Icon(Icons.camera_alt, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            // ── Fields ──
            Row(
              children: [
                Expanded(
                  child: _field(
                      controller: _firstNameController,
                      label: "First Name"),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _field(
                      controller: _lastNameController,
                      label: "Last Name"),
                ),
              ],
            ),

            SizedBox(height: 16),

            _field(
                controller: _languageController,
                label: "Language",
                icon: Icons.language),

            SizedBox(height: 16),

            _field(
                controller: _emailController,
                label: "Email",
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress),

            SizedBox(height: 16),

            _field(
                controller: _phoneController,
                label: "Phone",
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone),

            SizedBox(height: 32),

            // ── Save button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26)),
                  elevation: 0,
                ),
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() => _isLoading = true);
                        Future.delayed(Duration(milliseconds: 800), () {
                          setState(() => _isLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text("Profile updated!"),
                                backgroundColor: primary),
                          );
                          Navigator.pop(context);
                        });
                      },
                child: _isLoading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text("SAVE PROFILE",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600])),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Icon(icon, size: 17, color: Colors.grey[400])
                : null,
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding:
                EdgeInsets.symmetric(vertical: 13, horizontal: 16),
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
              borderSide:
                  BorderSide(color: Color(0xFF00C9A7), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}