import 'package:cloud_firestore/cloud_firestore.dart';

class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    this.imageUrl,
    this.available = true,
    this.displayOrder = 0,
    this.iconKey = 'restaurant',
    this.createdAt,
  });

  final String id;
  final String name;
  final String? imageUrl;
  final bool available;
  final int displayOrder;
  final String iconKey;
  final DateTime? createdAt;

  factory ProductCategory.fromMap(String id, Map<String, dynamic> data) {
    return ProductCategory(
      id: id,
      name: data['name'] as String? ?? '',
      imageUrl: data['imageUrl'] as String?,
      available: data['available'] as bool? ?? false,
      displayOrder: (data['displayOrder'] as num?)?.toInt() ?? 0,
      iconKey: data['iconKey'] as String? ?? 'restaurant',
      createdAt: _dateFrom(data['createdAt']),
    );
  }

  static DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) return value.toDate();
    return value is DateTime ? value : null;
  }
}
