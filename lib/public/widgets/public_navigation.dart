import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_routes.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';

class PublicNavigation extends StatelessWidget {
  const PublicNavigation({
    required this.onSectionTap,
    this.onMenuTap,
    this.tableNumber,
    super.key,
  });

  final void Function(String section) onSectionTap;
  final VoidCallback? onMenuTap;
  final String? tableNumber;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;
    final isNarrow = width < 430;
    final isNarrowest = width < 350;
    final compactButtonConstraints = isNarrowest
        ? const BoxConstraints.tightFor(width: 40, height: 40)
        : null;
    final settings = context.watch<CatalogProvider>().settings;
    return Container(
      decoration: const BoxDecoration(
        color: AppConstants.canvas,
        border: Border(bottom: BorderSide(color: AppConstants.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact
                  ? isNarrowest
                        ? 10
                        : 16
                  : AppConstants.horizontalPadding,
              vertical: 12,
            ),
            child: Row(
              children: [
                if (isCompact)
                  IconButton(
                    tooltip: 'Abrir menú',
                    onPressed:
                        onMenuTap ?? () => onSectionTap('catalogo'),
                    icon: const Icon(Icons.menu),
                    color: AppConstants.ink,
                    constraints: compactButtonConstraints,
                    padding: isNarrowest ? EdgeInsets.zero : null,
                  ),
                if (settings.logoUrl != null &&
                    settings.logoUrl!.trim().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      settings.logoUrl!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _defaultLogo(),
                    ),
                  )
                else
                  _defaultLogo(),
                const SizedBox(width: 8),
                Text(
                  settings.businessName,
                  style: TextStyle(
                    color: AppConstants.ink,
                    fontSize: isNarrowest
                        ? 15
                        : isCompact
                        ? 18
                        : 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                if (!isCompact) ...[
                  _NavTextButton(
                    label: 'Inicio',
                    onTap: () => onSectionTap('inicio'),
                  ),
                  _NavTextButton(
                    label: 'Menú',
                    onTap: () => onSectionTap('catalogo'),
                  ),
                  _NavTextButton(
                    label: 'Nosotros',
                    onTap: () => onSectionTap('negocio'),
                  ),
                ] else ...[
                  IconButton(
                    tooltip: 'Buscar productos',
                    onPressed: () => onSectionTap('catalogo'),
                    icon: const Icon(Icons.search),
                    constraints: compactButtonConstraints,
                    padding: isNarrowest ? EdgeInsets.zero : null,
                  ),
                ],
                Consumer<CartProvider>(
                  builder: (context, cart, _) {
                    final cartButton = Badge(
                      isLabelVisible: cart.totalItems > 0,
                      label: Text('${cart.totalItems}'),
                      child: const Icon(Icons.shopping_cart_outlined),
                    );
                    final cartRoute = tableNumber == null
                        ? AppRoutes.cart
                        : '${AppRoutes.cart}?mesa=${Uri.encodeQueryComponent(tableNumber!)}';
                    if (isNarrow) {
                      return IconButton(
                        tooltip: 'Ver carrito',
                        onPressed: () => context.push(cartRoute),
                        icon: cartButton,
                        color: AppConstants.primary,
                        constraints: compactButtonConstraints,
                        padding: isNarrowest ? EdgeInsets.zero : null,
                      );
                    }
                    return FilledButton.tonalIcon(
                      onPressed: () => context.push(cartRoute),
                      icon: cartButton,
                      label: Text(
                        isCompact
                            ? 'Carrito'
                            : 'Ver pedido (${cart.totalItems})',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppConstants.softOrange,
                        foregroundColor: AppConstants.ink,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _defaultLogo() => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.asset(
      'assets/images/chuplundun_logo.png',
      width: 44,
      height: 44,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.lunch_dining, color: AppConstants.primary, size: 30),
    ),
  );
}

class _NavTextButton extends StatelessWidget {
  const _NavTextButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: AppConstants.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
