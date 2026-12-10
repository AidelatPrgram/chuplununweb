import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.available,
    required this.imageUrl,
    required this.ingredients,
    required this.categoryId,
    required this.featured,
    this.createdAt,
    this.updatedAt,
    this.description = '',
  });

  final String id;
  final String name;
  final int price;
  final bool available;
  final String imageUrl;
  final List<String> ingredients;
  final String categoryId;
  final bool featured;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String description;

  factory Product.fromMap(String id, Map<String, dynamic> data) {
    return Product(
      id: id,
      name: data['name'] as String? ?? '',
      price: (data['price'] as num?)?.round() ?? 0,
      available: data['available'] as bool? ?? false,
      imageUrl: data['imageUrl'] as String? ?? '',
      ingredients: List<String>.from(data['ingredients'] as List? ?? const []),
      categoryId: data['categoryId'] as String? ?? '',
      featured: data['featured'] as bool? ?? false,
      createdAt: _dateFrom(data['createdAt']),
      updatedAt: _dateFrom(data['updatedAt']),
      description: data['description'] as String? ?? '',
    );
  }

  static DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) return value.toDate();
    return value is DateTime ? value : null;
  }
}
