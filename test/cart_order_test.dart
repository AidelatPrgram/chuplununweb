import 'package:chuplundun_web/models/business_settings.dart';
import 'package:chuplundun_web/models/product.dart';
import 'package:chuplundun_web/providers/cart_provider.dart';
import 'package:chuplundun_web/services/catalog_service.dart';
import 'package:chuplundun_web/services/order_service.dart';
import 'package:flutter_test/flutter_test.dart';

const product = Product(
  id: 'waffle',
  name: 'Waffle de la casa',
  price: 18000,
  available: true,
  imageUrl: '',
  ingredients: ['Waffle'],
  categoryId: 'antojos',
  featured: false,
);

void main() {
  test('demo catalog uses products and categories from the selected menu', () {
    expect(
      DemoCatalog.categories.map((category) => category.id),
      containsAll([
        'hamburguesas',
        'perros',
        'salchipapas',
        'picadas',
        'bebidas',
        'adiciones',
      ]),
    );
    expect(
      DemoCatalog.products
          .singleWhere((item) => item.id == 'pechichona')
          .price,
      26000,
    );
    expect(
      DemoCatalog.products
          .singleWhere((item) => item.id == 'picada-bochinchera')
          .price,
      43000,
    );
    expect(DemoCatalog.products.length, greaterThan(40));
  });

  test('uses the business WhatsApp and hours when remote values are blank', () {
    final settings = BusinessSettings.fromMap({
      'whatsappNumber': '',
      'hours': <String, String>{},
    });

    expect(settings.whatsappNumber, '+57 312 778 5487');
    expect(settings.hours, {
      'Lunes a domingo': '5:00 p. m. - 10:00 p. m.',
    });
    expect(
      OrderService().buildWhatsAppUri(settings.whatsappNumber, 'Pedido').path,
      '/573127785487',
    );
  });

  group('CartProvider', () {
    test('rejects unavailable products and calculates quantity subtotals', () {
      final cart = CartProvider();
      const unavailable = Product(
        id: 'sold-out',
        name: 'Agotado',
        price: 1000,
        available: false,
        imageUrl: '',
        ingredients: [],
        categoryId: 'antojos',
        featured: false,
      );

      expect(cart.add(unavailable), isFalse);
      expect(cart.add(product), isTrue);
      cart.increase(product.id);
      expect(cart.items.single.quantity, 2);
      expect(cart.items.single.subtotal, 36000);
      expect(cart.total, 36000);

      cart.decrease(product.id);
      expect(cart.total, 18000);
      cart.decrease(product.id);
      expect(cart.isEmpty, isTrue);
    });

    test('removes products and clears all items', () {
      final cart = CartProvider();
      cart.add(product);
      cart.remove(product.id);
      expect(cart.isEmpty, isTrue);
      cart.add(product);
      cart.clear();
      expect(cart.totalItems, 0);
    });
  });

  test('builds a complete WhatsApp order and encoded wa.me URI', () {
    final service = OrderService();
    final cart = CartProvider()..add(product);
    final message = service.buildMessage(
      customerName: 'Ana Pérez',
      customerPhone: '3001234567',
      orderType: 'Domicilio',
      paymentMethod: 'Transferencia',
      items: cart.items,
      total: cart.total,
      deliveryAddress: 'Calle 10 # 5-20',
    );

    expect(message, contains('Cliente: Ana Pérez'));
    expect(message, contains('WhatsApp: 3001234567'));
    expect(message, contains('Modalidad: Domicilio'));
    expect(message, contains('Método de pago: Transferencia'));
    expect(message, contains('Dirección: Calle 10 # 5-20'));
    expect(message, contains('Waffle de la casa x1'));
    expect(message, contains('c/u'));
    expect(message, contains('Subtotal:'));
    expect(message, contains('Total:'));
    expect(message, contains('18.000'));

    final uri = service.buildWhatsAppUri('+57 (300) 123-4567', message);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/573001234567');
    expect(uri.queryParameters['text'], message);
  });

  test('includes a table for in-restaurant QR orders', () {
    final service = OrderService();
    final cart = CartProvider()..add(product);
    final message = service.buildMessage(
      customerName: 'Ana',
      customerPhone: '3001234567',
      orderType: 'En el local',
      paymentMethod: 'Tarjeta',
      items: cart.items,
      total: cart.total,
      tableNumber: '12',
    );

    expect(message, contains('Modalidad: En el local'));
    expect(message, contains('Mesa: 12'));
    expect(message, isNot(contains('Dirección:')));
    expect(message, contains('Método de pago: Tarjeta'));
  });
}
