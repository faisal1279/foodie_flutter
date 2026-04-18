class Food {
  final String? id;
  final String name;
  final String subtitle;
  final String image;
  final double price;
  final String category;
  final double rating;
  final String? ownerEmail;

  Food({
    this.id,
    required this.name,
    required this.subtitle,
    required this.image,
    required this.price,
    required this.category,
    required this.rating,
    this.ownerEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'image': image,
      'price': price,
      'category': category,
      'rating': rating,
      'ownerEmail': ownerEmail,
    };
  }

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      id: map['id']?.toString(),
      name: (map['name'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      image: (map['image'] ?? '').toString(),
      price: map['price'] is int
          ? (map['price'] as int).toDouble()
          : (map['price'] ?? 0.0) as double,
      category: (map['category'] ?? '').toString(),
      rating: map['rating'] is int
          ? (map['rating'] as int).toDouble()
          : (map['rating'] ?? 0.0) as double,
      ownerEmail: map['ownerEmail']?.toString(),
    );
  }

  Food copyWith({
    String? id,
    String? name,
    String? subtitle,
    String? image,
    double? price,
    String? category,
    double? rating,
    String? ownerEmail,
  }) {
    return Food(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      image: image ?? this.image,
      price: price ?? this.price,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      ownerEmail: ownerEmail ?? this.ownerEmail,
    );
  }
}
