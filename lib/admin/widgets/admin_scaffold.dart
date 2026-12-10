import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_routes.dart';
import '../providers/admin_auth_provider.dart';

class AdminScaffold extends StatelessWidget {
  const AdminScaffold({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  static const _destinations = [
    (
      label: 'Resumen',
      icon: Icons.space_dashboard_outlined,
      path: AppRoutes.adminDashboard,
    ),
    (
      label: 'Productos',
      icon: Icons.inventory_2_outlined,
      path: AppRoutes.adminProducts,
    ),
    (
      label: 'Categorías',
      icon: Icons.category_outlined,
      path: AppRoutes.adminCategories,
    ),
    (
      label: 'Clientes',
      icon: Icons.people_outline,
      path: AppRoutes.adminCustomers,
    ),
    (
      label: 'Pedidos',
      icon: Icons.receipt_long_outlined,
      path: AppRoutes.adminOrders,
    ),
    (label: 'QR mesas', icon: Icons.qr_code_2, path: AppRoutes.adminTableQr),
    (
      label: 'Combo / promo',
      icon: Icons.local_offer_outlined,
      path: AppRoutes.adminAppearance,
    ),
    (label: 'Configuración', icon: Icons.tune, path: AppRoutes.adminSettings),
  ];

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await context.read<AdminAuthProvider>().signOut();
              if (context.mounted) context.go(AppRoutes.adminLogin);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final content = Padding(
            padding: const EdgeInsets.all(24),
            child: child,
          );
          if (compact) {
            return Column(
              children: [
                SizedBox(
                  height: 62,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final item in _destinations)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _DestinationButton(
                            label: item.label,
                            icon: item.icon,
                            path: item.path,
                            selected: currentPath == item.path,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(child: content),
              ],
            );
          }
          return Row(
            children: [
              Container(
                width: 240,
                color: AppConstants.card,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(12, 8, 12, 20),
                      child: Text(
                        'CHUPLUNDUN / ADMIN',
                        style: TextStyle(
                          color: AppConstants.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    for (final item in _destinations)
                      _DestinationButton(
                        label: item.label,
                        icon: item.icon,
                        path: item.path,
                        selected: currentPath == item.path,
                      ),
                  ],
                ),
              ),
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }
}

class _DestinationButton extends StatelessWidget {
  const _DestinationButton({
    required this.label,
    required this.icon,
    required this.path,
    required this.selected,
  });

  final String label;
  final IconData icon;
  final String path;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => context.go(path),
      icon: Icon(icon, size: 19),
      label: Text(label),
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        foregroundColor: selected ? Colors.white : AppConstants.ink,
        backgroundColor: selected ? AppConstants.primary : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}
