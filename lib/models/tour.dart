class Tour {
  final String? title;
  final int? price;
  final String? location;
  final String? image;
  final String? description;

  Tour({
    this.title,
    this.price,
    this.location,
    this.image,
    this.description,
  });

  factory Tour.fromJson(Map<String, dynamic> json) {
    return Tour(
      title: json['title'] as String?,
      price: json['price'] as int?,
      location: json['location'] as String?,
      image: json['image'] as String?,
      description: json['description'] as String?,
    );
  }
}