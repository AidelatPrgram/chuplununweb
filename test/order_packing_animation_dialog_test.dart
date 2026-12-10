import 'package:chuplundun_web/public/widgets/order_packing_animation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('packing animation completes and closes its overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const OrderPackingAnimationDialog(),
                ),
                child: const Text('Preparar'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Preparar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Empacando tu pedido...'), findsOneWidget);

    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(OrderPackingAnimationDialog), findsNothing);
    expect(find.text('Preparar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
