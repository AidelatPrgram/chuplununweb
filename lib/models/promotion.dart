class Promotion {
  const Promotion({
    this.id = 'daily_promotion',
    required this.title,
    required this.description,
    this.imageUrl = '',
    this.price,
    this.active = true,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final int? price;
  final bool active;

  factory Promotion.fromMap(String id, Map<String, dynamic> data) {
    return Promotion(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      price: (data['price'] as num?)?.round(),
      active: data['active'] as bool? ?? false,
    );
  }
}
