import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/business_settings.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/promotion.dart';

class CatalogService {
  CatalogService({required this.firebaseAvailable});

  final bool firebaseAvailable;

  Future<List<Product>> fetchProducts() async {
    final snapshot = await _db.collection('web_products').get();
    return snapshot.docs
        .map((doc) => Product.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final snapshot = await _db.collection('web_categories').get();
    return snapshot.docs
        .map((doc) => ProductCategory.fromMap(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  Future<BusinessSettings?> fetchSettings() async {
    final document = await _db.collection('web_settings').doc('public').get();
    final data = document.data();
    return data == null ? null : BusinessSettings.fromMap(data);
  }

  Future<Promotion?> fetchPromotion() async {
    final document = await _db
        .collection('web_banners')
        .doc('daily_promotion')
        .get();
    final data = document.data();
    return data == null ? null : Promotion.fromMap(document.id, data);
  }

  FirebaseFirestore get _db {
    if (!firebaseAvailable) {
      throw StateError('Firebase no está inicializado.');
    }
    return FirebaseFirestore.instance;
  }
}

class DemoCatalog {
  const DemoCatalog._();

  static const promotion = Promotion(
    title: 'Combo Chuplundun',
    description: 'Hamburguesa + papas + bebida',
    imageUrl:
        'https://images.unsplash.com/photo-1550547660-d9450f859349?w=1200',
    price: 39000,
  );

  static const categories = [
    ProductCategory(
      id: 'hamburguesas',
      name: 'Hamburguesas',
      displayOrder: 1,
      iconKey: 'burger',
    ),
    ProductCategory(
      id: 'perros',
      name: 'Perros calientes',
      displayOrder: 2,
      iconKey: 'hot_dog',
    ),
    ProductCategory(
      id: 'salchipapas',
      name: 'Salchipapas',
      displayOrder: 3,
      iconKey: 'salchipapa',
    ),
    ProductCategory(
      id: 'picadas',
      name: 'Picadas',
      displayOrder: 4,
      iconKey: 'combo',
    ),
    ProductCategory(
      id: 'bebidas',
      name: 'Bebidas',
      displayOrder: 5,
      iconKey: 'drink',
    ),
    ProductCategory(
      id: 'adiciones',
      name: 'Adicionales',
      displayOrder: 6,
      iconKey: 'addition',
    ),
    ProductCategory(
      id: 'papas',
      name: 'Papas',
      displayOrder: 7,
      iconKey: 'fries',
    ),
  ];

  static Product _item({
    required String id,
    required String name,
    required int price,
    required String categoryId,
    required String description,
    List<String> ingredients = const [],
    bool featured = false,
  }) {
    return Product(
      id: id,
      name: name,
      price: price,
      available: true,
      imageUrl: '',
      ingredients: ingredients,
      categoryId: categoryId,
      featured: featured,
      description: description,
    );
  }

  static final products = [
    _item(
      id: 'picada-tradicional-x2-gratinada',
      name: 'Picada Tradicional x2 · Gratinada',
      price: 35000,
      categoryId: 'picadas',
      description: 'Papas a la francesa y carnes de la casa.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra', 'queso'],
      featured: true,
    ),
    _item(
      id: 'picada-tradicional-x2-topping',
      name: 'Picada Tradicional x2 · Más topping',
      price: 40000,
      categoryId: 'picadas',
      description: 'Porción para 2 con topping adicional.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra'],
    ),
    _item(
      id: 'picada-tradicional-x3-gratinada',
      name: 'Picada Tradicional x3 · Gratinada',
      price: 46000,
      categoryId: 'picadas',
      description: 'Papas a la francesa y carnes de la casa.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra', 'queso'],
    ),
    _item(
      id: 'picada-tradicional-x3-topping',
      name: 'Picada Tradicional x3 · Más topping',
      price: 51000,
      categoryId: 'picadas',
      description: 'Porción para 3 con topping adicional.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra'],
    ),
    _item(
      id: 'picada-tradicional-x4-gratinada',
      name: 'Picada Tradicional x4 · Gratinada',
      price: 57000,
      categoryId: 'picadas',
      description: 'Papas a la francesa y carnes de la casa.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra', 'queso'],
    ),
    _item(
      id: 'picada-tradicional-x4-topping',
      name: 'Picada Tradicional x4 · Más topping',
      price: 62000,
      categoryId: 'picadas',
      description: 'Porción para 4 con topping adicional.',
      ingredients: ['papas', 'pollo', 'chorizo', 'butifarra'],
    ),
    _item(
      id: 'picada-premium-x2-gratinada',
      name: 'Picada Premium x2 · Gratinada',
      price: 39000,
      categoryId: 'picadas',
      description: 'Papas a la francesa, carnes y queso costeño.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo', 'queso'],
    ),
    _item(
      id: 'picada-premium-x2-topping',
      name: 'Picada Premium x2 · Más topping',
      price: 44000,
      categoryId: 'picadas',
      description: 'Porción premium para 2 con topping adicional.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo'],
    ),
    _item(
      id: 'picada-premium-x3-gratinada',
      name: 'Picada Premium x3 · Gratinada',
      price: 50000,
      categoryId: 'picadas',
      description: 'Papas a la francesa, carnes y queso costeño.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo', 'queso'],
    ),
    _item(
      id: 'picada-premium-x3-topping',
      name: 'Picada Premium x3 · Más topping',
      price: 55000,
      categoryId: 'picadas',
      description: 'Porción premium para 3 con topping adicional.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo'],
    ),
    _item(
      id: 'picada-premium-x4-gratinada',
      name: 'Picada Premium x4 · Gratinada',
      price: 62000,
      categoryId: 'picadas',
      description: 'Papas a la francesa, carnes y queso costeño.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo', 'queso'],
    ),
    _item(
      id: 'picada-premium-x4-topping',
      name: 'Picada Premium x4 · Más topping',
      price: 67000,
      categoryId: 'picadas',
      description: 'Porción premium para 4 con topping adicional.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo'],
    ),
    _item(
      id: 'picada-bochinchera',
      name: 'Picada Bochinchera',
      price: 43000,
      categoryId: 'picadas',
      description: 'Picada especial de la casa con varios toppings.',
      ingredients: ['papas', 'pollo', 'lomito de cerdo', 'chorizo', 'queso'],
      featured: true,
    ),
    _item(
      id: 'pechichona',
      name: 'Pechichona',
      price: 26000,
      categoryId: 'hamburguesas',
      description: 'Pan brioche, carne o pechuga BBQ, cheddar, mozzarella y tocineta.',
      ingredients: ['carne', 'pechuga', 'queso cheddar', 'mozzarella', 'tocineta'],
      featured: true,
    ),
    _item(
      id: 'consentida',
      name: 'Consentida',
      price: 30000,
      categoryId: 'hamburguesas',
      description: 'Carne premium, cheddar, mozzarella, cebolla caramelizada y chorizo.',
      ingredients: ['carne premium', 'queso cheddar', 'mozzarella', 'chorizo'],
    ),
    _item(
      id: 'cambambera',
      name: 'Cambambera',
      price: 27000,
      categoryId: 'hamburguesas',
      description: 'Carne premium, queso asiago, piña caramelizada y tocineta.',
      ingredients: ['carne premium', 'queso asiago', 'piña', 'tocineta'],
    ),
    _item(
      id: 'trochera',
      name: 'Trochera',
      price: 31000,
      categoryId: 'hamburguesas',
      description: 'Carne premium, pechuga, mozzarella, BBQ y salsa cremosa.',
      ingredients: ['carne premium', 'pechuga', 'mozzarella', 'BBQ'],
    ),
    _item(
      id: 'quesua',
      name: 'Quesua',
      price: 27000,
      categoryId: 'hamburguesas',
      description: 'Carne premium, mozzarella, queso crujiente y salsa de queso.',
      ingredients: ['carne premium', 'mozzarella', 'queso', 'tocineta'],
    ),
    _item(
      id: 'doble-piso',
      name: 'Doble Piso',
      price: 34000,
      categoryId: 'hamburguesas',
      description: 'Carne premium, mozzarella, tocineta y queso parmesano crujiente.',
      ingredients: ['carne premium', 'mozzarella', 'tocineta', 'parmesano'],
    ),
    _item(
      id: 'dog-premium',
      name: 'Dog Premium',
      price: 18000,
      categoryId: 'perros',
      description: 'Salchicha premium, cebolla grillé, papita ripio, queso y tocineta.',
      ingredients: ['salchicha', 'cebolla', 'papita ripio', 'queso', 'tocineta'],
      featured: true,
    ),
    _item(
      id: 'perro-suizo',
      name: 'Perro Suizo',
      price: 20000,
      categoryId: 'perros',
      description: 'Salchicha suiza, cebolla grillé, piña, queso y tocineta.',
      ingredients: ['salchicha suiza', 'cebolla', 'piña', 'queso', 'tocineta'],
    ),
    _item(
      id: 'hawaiano',
      name: 'Hawaiano',
      price: 19000,
      categoryId: 'perros',
      description: 'Salchicha premium, piña caramelizada, queso y tocineta.',
      ingredients: ['salchicha', 'piña', 'queso', 'tocineta'],
    ),
    _item(
      id: 'gran-danes-jr',
      name: 'Gran Danés Jr · 30 cm',
      price: 30000,
      categoryId: 'perros',
      description: 'Salchicha suiza de 30 cm con chorizo, butifarra y lomito.',
      ingredients: ['salchicha suiza', 'chorizo', 'butifarra', 'lomito'],
    ),
    _item(
      id: 'ranchero',
      name: 'Ranchero',
      price: 19000,
      categoryId: 'perros',
      description: 'Pan brioche, salchicha ranchera, pollo, tocineta y queso.',
      ingredients: ['salchicha ranchera', 'pollo', 'tocineta', 'queso'],
    ),
    _item(
      id: 'salchipapa-sencilla-gratinada',
      name: 'Salchipapa Sencilla · Gratinada',
      price: 19000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha de pollo.',
      ingredients: ['papas', 'salchicha de pollo'],
    ),
    _item(
      id: 'salchipapa-sencilla',
      name: 'Salchipapa Sencilla · Sin gratinar',
      price: 16000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha de pollo.',
      ingredients: ['papas', 'salchicha de pollo'],
    ),
    _item(
      id: 'salchipapa-suiza-gratinada',
      name: 'Salchipapa Suiza · Gratinada',
      price: 23000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha suiza.',
      ingredients: ['papas', 'salchicha suiza'],
    ),
    _item(
      id: 'salchipapa-suiza',
      name: 'Salchipapa Suiza · Sin gratinar',
      price: 20000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha suiza.',
      ingredients: ['papas', 'salchicha suiza'],
    ),
    _item(
      id: 'salchipapa-ranchera-gratinada',
      name: 'Salchipapa Ranchera · Gratinada',
      price: 22000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha ranchera.',
      ingredients: ['papas', 'salchicha ranchera'],
    ),
    _item(
      id: 'salchipapa-ranchera',
      name: 'Salchipapa Ranchera · Sin gratinar',
      price: 19000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchicha ranchera.',
      ingredients: ['papas', 'salchicha ranchera'],
    ),
    _item(
      id: 'salchipapa-salchichero-gratinado',
      name: 'Salchipapa Salchichero · Gratinada',
      price: 29000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchichas ranchera y cerdo.',
      ingredients: ['papas', 'salchicha ranchera', 'salchicha de cerdo'],
    ),
    _item(
      id: 'salchipapa-salchichero',
      name: 'Salchipapa Salchichero · Sin gratinar',
      price: 26000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa y salchichas ranchera y cerdo.',
      ingredients: ['papas', 'salchicha ranchera', 'salchicha de cerdo'],
    ),
    _item(
      id: 'salchipapa-salchipollo-gratinado',
      name: 'Salchipollo · Gratinada',
      price: 29000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha suiza y pollo.',
      ingredients: ['papas', 'salchicha suiza', 'pollo'],
    ),
    _item(
      id: 'salchipapa-salchipollo',
      name: 'Salchipollo · Sin gratinar',
      price: 26000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha suiza y pollo.',
      ingredients: ['papas', 'salchicha suiza', 'pollo'],
    ),
    _item(
      id: 'salchipapa-salchicarne-gratinada',
      name: 'Salchicarne · Gratinada',
      price: 30000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha y carne.',
      ingredients: ['papas', 'salchicha', 'carne'],
    ),
    _item(
      id: 'salchipapa-salchicarne',
      name: 'Salchicarne · Sin gratinar',
      price: 27000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha y carne.',
      ingredients: ['papas', 'salchicha', 'carne'],
    ),
    _item(
      id: 'salchipapa-trifasica-gratinada',
      name: 'Trifásica · Gratinada',
      price: 27000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha, butifarra y chorizo.',
      ingredients: ['papas', 'salchicha', 'butifarra', 'chorizo'],
      featured: true,
    ),
    _item(
      id: 'salchipapa-trifasica',
      name: 'Trifásica · Sin gratinar',
      price: 24000,
      categoryId: 'salchipapas',
      description: 'Papas a la francesa, salchicha, butifarra y chorizo.',
      ingredients: ['papas', 'salchicha', 'butifarra', 'chorizo'],
    ),
    _item(
      id: 'agua-brisa',
      name: 'Agua Brisa',
      price: 3500,
      categoryId: 'bebidas',
      description: 'Agua personal.',
    ),
    _item(
      id: 'agua-saborizada',
      name: 'Agua saborizada',
      price: 3000,
      categoryId: 'bebidas',
      description: 'Presentación personal.',
    ),
    _item(
      id: 'agua-saborizada-15l',
      name: 'Agua saborizada 1.5 L',
      price: 6000,
      categoryId: 'bebidas',
      description: 'Botella de 1.5 litros.',
    ),
    _item(
      id: 'gaseosa-personal',
      name: 'Gaseosa personal',
      price: 4000,
      categoryId: 'bebidas',
      description: 'Presentación personal.',
    ),
    _item(
      id: 'coca-cola-personal',
      name: 'Coca-Cola personal',
      price: 5000,
      categoryId: 'bebidas',
      description: 'Presentación personal.',
    ),
    _item(
      id: 'coca-cola-15l',
      name: 'Coca-Cola 1.5 L',
      price: 8000,
      categoryId: 'bebidas',
      description: 'Botella de 1.5 litros.',
    ),
    _item(
      id: 'gaseosa-15l',
      name: 'Gaseosa 1.5 L',
      price: 6000,
      categoryId: 'bebidas',
      description: 'Botella de 1.5 litros.',
    ),
    _item(
      id: 'jugo-hot-personal',
      name: 'Jugo Hot personal',
      price: 3500,
      categoryId: 'bebidas',
      description: 'Jugo en presentación personal.',
    ),
    _item(
      id: 'jugo-hot-15l',
      name: 'Jugo Hot 1.5 L',
      price: 5500,
      categoryId: 'bebidas',
      description: 'Jugo en botella de 1.5 litros.',
    ),
    _item(
      id: 'adicion-tocineta',
      name: 'Adición de tocineta',
      price: 3000,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-ranchera',
      name: 'Adición de salchicha ranchera',
      price: 5500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-suiza',
      name: 'Adición de salchicha suiza',
      price: 6500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-porcion-papas',
      name: 'Porción de papas',
      price: 6000,
      categoryId: 'adiciones',
      description: 'Papas a la francesa.',
    ),
    _item(
      id: 'adicion-papas-queso',
      name: 'Papas + queso',
      price: 9000,
      categoryId: 'adiciones',
      description: 'Porción de papas con queso.',
    ),
    _item(
      id: 'adicion-pechuga',
      name: 'Adición de pechuga',
      price: 6500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-carne-burger',
      name: 'Carne burger',
      price: 10000,
      categoryId: 'adiciones',
      description: 'Porción adicional de carne.',
    ),
    _item(
      id: 'adicion-lomo-cerdo',
      name: 'Lomo de cerdo',
      price: 7500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-chorizo',
      name: 'Adición de chorizo',
      price: 4500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-butifarra',
      name: 'Adición de butifarra',
      price: 4500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-aros-tocineta',
      name: 'Aros de tocineta',
      price: 4500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
    _item(
      id: 'adicion-aros-cebolla',
      name: 'Aros de cebolla',
      price: 3500,
      categoryId: 'adiciones',
      description: 'Porción adicional.',
    ),
  ];
}
