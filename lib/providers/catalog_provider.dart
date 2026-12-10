import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/business_settings.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/promotion.dart';
import '../services/catalog_service.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider({required CatalogService service, this.firebaseError})
    : _service = service;

  final CatalogService _service;
  final String? firebaseError;
  List<Product> products = const [];
  List<ProductCategory> categories = const [];
  BusinessSettings settings = const BusinessSettings();
  Promotion? promotion;
  bool isLoading = true;
  String? notice;
  String searchQuery = '';
  String? selectedCategoryId;

  List<Product> get visibleProducts {
    return products.where((product) {
      final matchesCategory =
          selectedCategoryId == null ||
          product.categoryId == selectedCategoryId;
      final query = searchQuery.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.ingredients.any((item) => item.toLowerCase().contains(query));
      return product.available && matchesCategory && matchesQuery;
    }).toList();
  }

  List<Product> get featuredProducts => products
      .where((product) => product.available && product.featured)
      .toList();

  Product? get promotionProduct {
    final current = promotion;
    if (current == null || !current.active || current.price == null) {
      return null;
    }
    return Product(
      id: current.id,
      name: current.title,
      price: current.price!,
      available: true,
      imageUrl: current.imageUrl,
      ingredients: const [],
      categoryId: 'combos',
      featured: true,
      description: current.description,
    );
  }

  Future<void> load() async {
    isLoading = true;
    notice = null;
    notifyListeners();
    if (!_service.firebaseAvailable) {
      _loadDemo(
        firebaseError == null
            ? 'Firebase no está disponible. Mostrando productos de ejemplo.'
            : 'No se pudo iniciar Firebase: $firebaseError. '
                  'Mostrando productos de ejemplo.',
      );
      return;
    }
    try {
      final result = await Future.wait([
        _service.fetchProducts(),
        _service.fetchCategories(),
        _service.fetchSettings(),
        _service.fetchPromotion(),
      ]);
      final remoteProducts = result[0] as List<Product>;
      final remoteCategories = result[1] as List<ProductCategory>;
      final remoteSettings = result[2] as BusinessSettings?;
      final remotePromotion = result[3] as Promotion?;
      products = remoteProducts.isEmpty ? DemoCatalog.products : remoteProducts;
      categories = remoteCategories.isEmpty
          ? DemoCatalog.categories
          : remoteCategories.where((category) => category.available).toList();
      settings = remoteSettings ?? const BusinessSettings();
      promotion = remotePromotion ?? DemoCatalog.promotion;
      if (remoteProducts.isEmpty || remoteCategories.isEmpty) {
        notice =
            'Mostrando datos de ejemplo mientras se configura el catálogo.';
      }
    } on FirebaseException catch (error) {
      _loadDemo(
        'No se pudo leer el catálogo (${error.code}). Se muestran datos de ejemplo.',
      );
    }
    isLoading = false;
    notifyListeners();
  }

  void _loadDemo(String message) {
    products = DemoCatalog.products;
    categories = DemoCatalog.categories;
    settings = const BusinessSettings();
    promotion = DemoCatalog.promotion;
    notice = message;
    isLoading = false;
    notifyListeners();
  }

  void search(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String? id) {
    selectedCategoryId = id;
    notifyListeners();
  }
}
