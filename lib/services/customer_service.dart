import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/customer_order.dart';
import '../models/customer_profile.dart';

class CustomerService {
  CustomerService({required this.firebaseAvailable});

  final bool firebaseAvailable;

  FirebaseAuth get _auth {
    if (!firebaseAvailable) throw StateError('Firebase no está disponible.');
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    if (!firebaseAvailable) throw StateError('Firebase no está disponible.');
    return FirebaseFirestore.instance;
  }

  User? get currentUser =>
      firebaseAvailable ? FirebaseAuth.instance.currentUser : null;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserCredential> signInWithGoogle() {
    if (!kIsWeb) {
      throw UnsupportedError('Google Sign-In está disponible en la página web.');
    }
    final provider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    return _auth.signInWithPopup(provider);
  }

  Future<CustomerProfile?> fetchProfile(String uid) async {
    final document = await _firestore.collection('web_customers').doc(uid).get();
    final data = document.data();
    return data == null ? null : CustomerProfile.fromMap(document.id, data);
  }

  Future<CustomerProfile> saveProfile({
    required String name,
    required String whatsapp,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null || !user.emailVerified) {
      throw StateError('Inicia sesión con un Gmail verificado para registrarte.');
    }
    final normalizedName = name.trim();
    final normalizedPhone = whatsapp.trim();
    if (normalizedName.isEmpty || normalizedName.length > 100) {
      throw ArgumentError.value(name, 'name', 'Escribe un nombre válido.');
    }
    final phoneDigits = normalizedPhone.replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length < 7 || normalizedPhone.length > 25) {
      throw ArgumentError.value(
        whatsapp,
        'whatsapp',
        'Escribe un WhatsApp válido.',
      );
    }

    final reference = _firestore.collection('web_customers').doc(user.uid);
    final existing = await reference.get();
    final existingCreatedAt = existing.data()?['createdAt'];
    await reference.set({
      'name': normalizedName,
      'email': user.email,
      'whatsapp': normalizedPhone,
      'createdAt': existingCreatedAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final profile = await fetchProfile(user.uid);
    if (profile == null) {
      throw StateError('No se pudo confirmar el perfil guardado.');
    }
    return profile;
  }

  Future<String> saveOrder({
    required CustomerProfile customer,
    required String orderType,
    required String paymentMethod,
    required List<CartItem> items,
    required int total,
    String? deliveryAddress,
    String? tableNumber,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != customer.uid) {
      throw StateError('Inicia sesión con la cuenta del cliente registrado.');
    }
    final document = await _firestore.collection('web_orders').add({
      'customerUid': customer.uid,
      'customerName': customer.name,
      'customerEmail': customer.email,
      'customerPhone': customer.whatsapp,
      'orderType': orderType,
      'paymentMethod': paymentMethod,
      if (deliveryAddress != null && deliveryAddress.trim().isNotEmpty)
        'deliveryAddress': deliveryAddress.trim(),
      if (tableNumber != null && tableNumber.trim().isNotEmpty)
        'tableNumber': tableNumber.trim(),
      'items': [
        for (final item in items)
          {
            'productId': item.product.id,
            'name': item.product.name,
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
            'subtotal': item.subtotal,
          },
      ],
      'total': total,
      'status': 'prepared_for_whatsapp',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return document.id;
  }

  Future<List<CustomerProfile>> fetchCustomers() async {
    final snapshot = await _firestore
        .collection('web_customers')
        .orderBy('name')
        .get();
    return snapshot.docs
        .map((document) => CustomerProfile.fromMap(document.id, document.data()))
        .toList();
  }

  Future<List<CustomerOrder>> fetchOrders({String? customerUid}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('web_orders');
    if (customerUid != null) {
      query = query.where('customerUid', isEqualTo: customerUid);
    } else {
      query = query.orderBy('createdAt', descending: true);
    }
    final snapshot = await query.get();
    final orders = snapshot.docs
        .map((document) => CustomerOrder.fromMap(document.id, document.data()))
        .toList();
    if (customerUid != null) {
      orders.sort(
        (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
    }
    return orders;
  }

  Future<void> deleteOrder(String orderId) {
    return _firestore.collection('web_orders').doc(orderId).delete();
  }

  Future<void> deleteCustomerAndOrders(String uid) async {
    final orders = _firestore.collection('web_orders');
    while (true) {
      final batch = _firestore.batch();
      final snapshot = await orders
          .where('customerUid', isEqualTo: uid)
          .limit(400)
          .get();
      if (snapshot.docs.isEmpty) break;
      for (final document in snapshot.docs) {
        batch.delete(document.reference);
      }
      await batch.commit();
    }
    await _firestore.collection('web_customers').doc(uid).delete();
  }
}
