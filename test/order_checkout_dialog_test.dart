import 'package:chuplundun_web/models/cart_item.dart';
import 'package:chuplundun_web/models/product.dart';
import 'package:chuplundun_web/providers/customer_auth_provider.dart';
import 'package:chuplundun_web/public/widgets/order_checkout_dialog.dart';
import 'package:chuplundun_web/services/customer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _product = Product(
  id: 'burger',
  name: 'Hamburguesa',
  price: 25000,
  available: true,
  imageUrl: '',
  ingredients: [],
  categoryId: 'hamburguesas',
  featured: false,
);

void main() {
  testWidgets('checkout layout recovers after the keyboard closes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (context) => const OrderCheckoutDialog(
                    businessPhone: '573001234567',
                    paymentMethods: ['Efectivo'],
                    items: [
                      CartItem(
                        product: _product,
                        quantity: 1,
                        unitPrice: 25000,
                      ),
                    ],
                    total: 25000,
                  ),
                ),
                child: const Text('Abrir pedido'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir pedido'));
    await tester.pumpAndSettle();
    final appHeightBeforeCheckout = tester
        .getSize(find.byType(Scaffold).first)
        .height;
    await tester.tap(find.text('Domicilio'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.tap(find.byType(TextFormField).last);
    await tester.pump();

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      MediaQuery.viewInsetsOf(
        tester.element(find.byType(OrderCheckoutDialog)),
      ).bottom,
      280,
    );

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      MediaQuery.viewInsetsOf(
        tester.element(find.byType(OrderCheckoutDialog)),
      ).bottom,
      0,
    );
    expect(find.text('Dirección para el domicilio *'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(OrderCheckoutDialog), findsNothing);
    expect(find.text('Abrir pedido'), findsOneWidget);
    expect(
      tester.getSize(find.byType(Scaffold).first).height,
      appHeightBeforeCheckout,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a table QR preselects local service and delivery asks address', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OrderCheckoutDialog(
            businessPhone: '573001234567',
            paymentMethods: ['Efectivo', 'Transferencia', 'Tarjeta'],
            items: [CartItem(product: _product, quantity: 1, unitPrice: 25000)],
            total: 25000,
            tableNumber: '12',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pedido desde la mesa 12'), findsOneWidget);
    expect(find.text('Dirección para el domicilio *'), findsNothing);

    await tester.tap(find.text('Domicilio'));
    await tester.pumpAndSettle();

    expect(find.text('Dirección para el domicilio *'), findsOneWidget);
  });

  testWidgets('registered customers must identify their Google account', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CustomerService>(
            create: (_) => CustomerService(firebaseAvailable: false),
          ),
          ChangeNotifierProvider(
            create: (_) => CustomerAuthProvider(
              service: CustomerService(firebaseAvailable: false),
              firebaseAvailable: false,
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: OrderCheckoutDialog(
              businessPhone: '573001234567',
              paymentMethods: ['Efectivo'],
              items: [
                CartItem(product: _product, quantity: 1, unitPrice: 25000),
              ],
              total: 25000,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estoy en el local'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cliente nuevo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cliente nuevo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soy cliente registrado').last);
    await tester.pumpAndSettle();

    expect(find.text('Gmail de registro *'), findsOneWidget);
    expect(find.text('Verificar con Google'), findsOneWidget);
  });
}
