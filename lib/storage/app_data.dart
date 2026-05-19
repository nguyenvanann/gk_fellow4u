import '../models/tour.dart';

enum TripStatus { current, next, past, cancelled }

class TripItem {
  final String id;
  final String title;
  final String location;
  final String date;
  final String image;
  final String guideAvatar;
  final String guideName;
  final int price;
  TripStatus status;
  final int travelers;
  final String language;
  final String notes;

  TripItem({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    required this.image,
    required this.guideAvatar,
    required this.guideName,
    required this.price,
    required this.status,
    this.travelers = 1,
    this.language = "English",
    this.notes = "",
  });
}

class AppData {
  static List<Tour> bookings = [];
  static List<Tour> favorites = [];

  static List<TripItem> trips = [
    TripItem(
      id: "1",
      title: "Da Nang – Hoi An",
      location: "Da Nang, Vietnam",
      date: "Jan 30, 2020",
      image: "https://picsum.photos/400/250?random=10",
      guideAvatar: "https://i.pravatar.cc/100?img=10",
      guideName: "Tuan Tran",
      price: 120,
      status: TripStatus.current,
      travelers: 2,
      language: "Vietnamese",
    ),
    TripItem(
      id: "2",
      title: "Thailand Tour",
      location: "Bangkok, Thailand",
      date: "Feb 10, 2020",
      image: "https://picsum.photos/400/250?random=20",
      guideAvatar: "https://i.pravatar.cc/100?img=20",
      guideName: "Emmy",
      price: 250,
      status: TripStatus.next,
      travelers: 3,
      language: "English",
    ),
    TripItem(
      id: "3",
      title: "Ha Noi – Ha Long Bay",
      location: "Ha Noi, Vietnam",
      date: "Dec 15, 2019",
      image: "https://picsum.photos/400/250?random=30",
      guideAvatar: "https://i.pravatar.cc/100?img=30",
      guideName: "Linh Ha",
      price: 180,
      status: TripStatus.past,
      travelers: 1,
      language: "Vietnamese",
    ),
    TripItem(
      id: "4",
      title: "Melbourne – Sydney",
      location: "Australia",
      date: "Mar 5, 2020",
      image: "https://picsum.photos/400/250?random=40",
      guideAvatar: "https://i.pravatar.cc/100?img=40",
      guideName: "Not assigned",
      price: 600,
      status: TripStatus.next,
      travelers: 4,
      language: "English",
    ),
  ];
}