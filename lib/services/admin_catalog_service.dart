import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'catalog_service.dart';

class AdminCatalogService {
  AdminCatalogService({required this.firebaseAvailable});

  final bool firebaseAvailable;

  FirebaseFirestore get _firestore {
    if (!firebaseAvailable) {
      throw StateError('Firebase no está disponible.');
    }
    return FirebaseFirestore.instance;
  }

  Future<void> _ensureSuperAdmin() async {
    if (!firebaseAvailable) {
      throw StateError('Firebase no está disponible.');
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Se requiere una sesión administrativa.');
    }
    final document = await _firestore
        .collection('web_admins')
        .doc(user.uid)
        .get();
    final data = document.data();
    if (!document.exists ||
        data?['active'] != true ||
        data?['role'] != 'superadmin') {
      throw StateError('Esta cuenta no tiene permisos de superadministrador.');
    }
  }

  CollectionReference<Map<String, dynamic>> _collection(String name) =>
      _firestore.collection(name);

  Future<void> seedInitialCatalogIfEmpty() async {
    await _ensureSuperAdmin();
    final snapshots = await Future.wait([
      _collection('web_products').limit(1).get(),
      _collection('web_categories').limit(1).get(),
    ]);
    if (snapshots.any((snapshot) => snapshot.docs.isNotEmpty)) return;

    final batch = _firestore.batch();
    final products = _collection('web_products');
    for (final product in DemoCatalog.products) {
      batch.set(products.doc(product.id), {
        'name': product.name,
        'price': product.price,
        'available': product.available,
        'imageUrl': product.imageUrl,
        'ingredients': product.ingredients,
        'categoryId': product.categoryId,
        'featured': product.featured,
        'description': product.description,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final categories = _collection('web_categories');
    for (final category in DemoCatalog.categories) {
      batch.set(categories.doc(category.id), {
        'name': category.name,
        'imageUrl': category.imageUrl,
        'available': category.available,
        'displayOrder': category.displayOrder,
        'iconKey': category.iconKey,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> products() async {
    final result = await _collection('web_products').get();
    return result.docs;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> categories() async {
    final result = await _collection('web_categories').get();
    return result.docs;
  }

  Future<void> saveProduct({
    String? id,
    required Map<String, Object?> values,
  }) async {
    await _ensureSuperAdmin();
    final collection = _collection('web_products');
    final data = <String, Object?>{
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await collection.add(data);
    } else {
      await collection.doc(id).set(data, SetOptions(merge: true));
    }
  }

  Future<void> deleteProduct(String id) async {
    await _ensureSuperAdmin();
    await _collection('web_products').doc(id).delete();
  }

  Future<void> saveCategory({
    String? id,
    required Map<String, Object?> values,
  }) async {
    await _ensureSuperAdmin();
    final collection = _collection('web_categories');
    final data = <String, Object?>{
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await collection.add(data);
    } else {
      await collection.doc(id).set(data, SetOptions(merge: true));
    }
  }

  Future<void> deleteCategory(String id) async {
    await _ensureSuperAdmin();
    final attachedProducts = await _collection(
      'web_products',
    ).where('categoryId', isEqualTo: id).limit(1).get();
    if (attachedProducts.docs.isNotEmpty) {
      throw StateError(
        'No se puede eliminar: hay productos que pertenecen a esta categoría.',
      );
    }
    await _collection('web_categories').doc(id).delete();
  }

  Future<void> savePromotion(Map<String, Object?> values) async {
    await _ensureSuperAdmin();
    await _collection('web_banners').doc('daily_promotion').set({
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveSettings(Map<String, Object?> values) async {
    await _ensureSuperAdmin();
    await _collection('web_settings').doc('public').set({
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
