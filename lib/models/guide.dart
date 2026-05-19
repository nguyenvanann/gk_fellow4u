class GuideModel {
  final String id;
  final String name;
  final String avatar;
  final double rating;
  final int reviews;
  final String experience;
  final String languages;
  final String description;
  final bool isOnline;

  GuideModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.rating,
    required this.reviews,
    required this.experience,
    required this.languages,
    required this.description,
    required this.isOnline,
  });

  factory GuideModel.fromJson(Map<String, dynamic> json) {
    return GuideModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? 'https://i.pravatar.cc/100?img=1',
      rating: (json['rating'] ?? 5.0).toDouble(),
      reviews: (json['reviews'] ?? 0).toInt(),
      experience: json['experience'] ?? '',
      languages: json['languages'] ?? '',
      description: json['description'] ?? '',
      isOnline: json['isOnline'] ?? false,
    );
  }
}