import 'package:chuplundun_web/core/routing/app_routes.dart';
import 'package:chuplundun_web/public/widgets/public_side_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('customer drawer option opens customer registration', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => Scaffold(
            endDrawer: const PublicSideDrawer(onAboutTap: _noop),
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => Scaffold.of(context).openEndDrawer(),
                child: const Text('Abrir menú'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.customer,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Registro de cliente'))),
        ),
        GoRoute(
          path: AppRoutes.adminLogin,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Acceso superadmin'))),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cliente'));
    await tester.pumpAndSettle();

    expect(find.text('Registro de cliente'), findsOneWidget);
  });
}

void _noop() {}
