import 'tour.dart';

class TripModel {
  final String id;
  final String userId;
  final Tour? tour;
  final DateTime? startDate;
  final int members;
  final String status; // "current" | "next" | "past" | "cancelled"

  TripModel({
    required this.id,
    required this.userId,
    this.tour,
    this.startDate,
    required this.members,
    this.status = 'next',
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['user'] is String
          ? json['user']
          : (json['user']?['_id'] ?? ''),
      tour: json['tour'] != null && json['tour'] is Map
          ? Tour.fromJson(json['tour'])
          : null,
      startDate: json['start_date'] != null
          ? DateTime.tryParse(json['start_date'])
          : null,
      members: (json['members'] ?? 1).toInt(),
      status: json['status'] ?? 'next', // ← FIX: parse status từ API
    );
  }

  String get title => tour?.title ?? 'Trip';
  String get location => tour?.location ?? '';
  String get image => tour?.image ?? '';
  int get price => tour?.price ?? 0;
}