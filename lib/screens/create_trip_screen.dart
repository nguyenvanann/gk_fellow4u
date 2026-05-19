import 'package:flutter/material.dart';
import '../storage/app_data.dart';

class CreateTripScreen extends StatefulWidget {
  @override
  _CreateTripScreenState createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _titleController = TextEditingController();
  final _destinationController = TextEditingController();
  final _languageController = TextEditingController();
  final _notesController = TextEditingController();

  int _travelers = 1;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedImage;
  bool _isLoading = false;

  final Color primary = const Color(0xFF00C9A7);

  final List<String> _sampleImages = [
    "https://picsum.photos/400/250?random=1",
    "https://picsum.photos/400/250?random=2",
    "https://picsum.photos/400/250?random=3",
    "https://picsum.photos/400/250?random=4",
  ];

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? d) {
    if (d == null) return "Select date";
    return "${d.day}/${d.month}/${d.year}";
  }

  void _createTrip() {
    if (_titleController.text.trim().isEmpty ||
        _destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill title and destination")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final newTrip = TripItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      location: _destinationController.text.trim(),
      date: _startDate != null ? _formatDate(_startDate) : "TBD",
      image: _selectedImage ??
          "https://picsum.photos/400/250?random=${DateTime.now().second}",
      guideAvatar: "https://i.pravatar.cc/100?img=5",
      guideName: "Not assigned",
      price: 0,
      status: TripStatus.next,
      travelers: _travelers,
      language: _languageController.text.trim().isEmpty
          ? "English"
          : _languageController.text.trim(),
      notes: _notesController.text.trim(),
    );

    AppData.trips.add(newTrip);

    Future.delayed(Duration(milliseconds: 600), () {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Trip created successfully!"),
          backgroundColor: primary,
        ),
      );
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Create New Trip",
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Trip Title ──
            _label("Trip Title"),
            SizedBox(height: 8),
            _textField(
              controller: _titleController,
              hint: "Travelling Summer",
              icon: Icons.title,
            ),

            SizedBox(height: 18),

            // ── Destination ──
            _label("Destination"),
            SizedBox(height: 8),
            _textField(
              controller: _destinationController,
              hint: "Da Nang, Vietnam",
              icon: Icons.location_on_outlined,
            ),

            SizedBox(height: 18),

            // ── Number of travelers ──
            _label("Number of travelers"),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.people_outline,
                      size: 18, color: Colors.grey[400]),
                  SizedBox(width: 10),
                  Text(
                    "$_travelers traveler${_travelers > 1 ? 's' : ''}",
                    style: TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.remove_circle_outline,
                        color: Colors.grey[400]),
                    onPressed: () {
                      if (_travelers > 1)
                        setState(() => _travelers--);
                    },
                  ),
                  Text(
                    "$_travelers",
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle_outline, color: primary),
                    onPressed: () => setState(() => _travelers++),
                  ),
                ],
              ),
            ),

            SizedBox(height: 18),

            // ── Dates ──
            _label("Country Language"),
            SizedBox(height: 8),
            _textField(
              controller: _languageController,
              hint: "English",
              icon: Icons.language,
            ),

            SizedBox(height: 18),

            // ── Date range ──
            _label("Trip Dates"),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickDate(true),
                    child: _dateBox("Start", _formatDate(_startDate)),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickDate(false),
                    child: _dateBox("End", _formatDate(_endDate)),
                  ),
                ),
              ],
            ),

            SizedBox(height: 18),

            // ── Notes ──
            _label("Notes"),
            SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              style: TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: "Any special requests or notes...",
                hintStyle:
                    TextStyle(color: Colors.grey[400], fontSize: 13),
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

            SizedBox(height: 18),

            // ── Cover image ──
            _label("Choose Cover Image"),
            SizedBox(height: 10),
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _sampleImages.length,
                itemBuilder: (context, i) {
                  final img = _sampleImages[i];
                  final selected = _selectedImage == img;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedImage = img),
                    child: Container(
                      width: 120,
                      margin: EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? primary : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(color: Color(0xFF00C9A7), child: Center(child: Icon(Icons.image, size: 30, color: Colors.white30))),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 32),

            // ── Create Button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _createTrip,
                child: _isLoading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        "CREATE",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
          borderSide: BorderSide(color: Color(0xFF00C9A7), width: 1.5),
        ),
      ),
    );
  }

  Widget _dateBox(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, size: 15, color: Colors.grey[400]),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey[400])),
              Text(value,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E))),
            ],
          ),
        ],
      ),
    );
  }
}