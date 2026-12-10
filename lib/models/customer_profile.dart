import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerProfile {
  const CustomerProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.whatsapp,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String whatsapp;
  final DateTime? createdAt;

  factory CustomerProfile.fromMap(String uid, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return CustomerProfile(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      whatsapp: data['whatsapp'] as String? ?? '',
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : createdAt is DateTime
          ? createdAt
          : null,
    );
  }
}
