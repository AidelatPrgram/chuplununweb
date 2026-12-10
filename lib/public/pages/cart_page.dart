import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/formatters.dart';
import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../widgets/order_checkout_dialog.dart';

class CartPage extends StatelessWidget {
  const CartPage({this.tableNumber, super.key});

  final String? tableNumber;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final settings = context.watch<CatalogProvider>().settings;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu carrito'),
        leading: IconButton(
          onPressed: () => context.go(
            tableNumber == null
                ? AppRoutes.home
                : '${AppRoutes.home}?mesa=${Uri.encodeQueryComponent(tableNumber!)}',
          ),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: cart.isEmpty
          ? const _EmptyCart()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 780;
                    final items = _CartItems(items: cart.items);
                    final summary = _OrderForm(
                      businessPhone: settings.whatsappNumber,
                      paymentMethods: settings.paymentMethods,
                      items: cart.items,
                      total: cart.total,
                      tableNumber: tableNumber,
                    );
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(
                        constraints.maxWidth < 380 ? 12 : 24,
                      ),
                      child: compact
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                items,
                                const SizedBox(height: 24),
                                summary,
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: items),
                                const SizedBox(width: 24),
                                Expanded(flex: 2, child: summary),
                              ],
                            ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            color: AppConstants.primary,
            size: 54,
          ),
          const SizedBox(height: 16),
          Text(
            'Tu carrito está esperando algo rico.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Volver al menú'),
          ),
        ],
      ),
    );
  }
}

class _CartItems extends StatelessWidget {
  const _CartItems({required this.items});

  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 480;
    return Column(
      children: [
        for (final item in items)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: EdgeInsets.all(isCompact ? 12 : 16),
              child: isCompact
                  ? Column(
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: Color(0xFFEDE9DE),
                              child: Icon(
                                Icons.local_cafe,
                                color: AppConstants.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${formatPrice(item.unitPrice)} c/u'),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Eliminar producto',
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () => context
                                  .read<CartProvider>()
                                  .remove(item.product.id),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppConstants.accent,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Subtotal: ${formatPrice(item.subtotal)}',
                                style: const TextStyle(
                                  color: AppConstants.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Disminuir cantidad',
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () => context
                                  .read<CartProvider>()
                                  .decrease(item.product.id),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Aumentar cantidad',
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () => context
                                  .read<CartProvider>()
                                  .increase(item.product.id),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFEDE9DE),
                          child: Icon(
                            Icons.local_cafe,
                            color: AppConstants.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('${formatPrice(item.unitPrice)} c/u'),
                              const SizedBox(height: 6),
                              Text(
                                'Subtotal: ${formatPrice(item.subtotal)}',
                                style: const TextStyle(
                                  color: AppConstants.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Disminuir cantidad',
                          onPressed: () => context
                              .read<CartProvider>()
                              .decrease(item.product.id),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          tooltip: 'Aumentar cantidad',
                          onPressed: () => context
                              .read<CartProvider>()
                              .increase(item.product.id),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                        IconButton(
                          tooltip: 'Eliminar producto',
                          onPressed: () => context.read<CartProvider>().remove(
                            item.product.id,
                          ),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppConstants.accent,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: context.read<CartProvider>().clear,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Vaciar carrito'),
          ),
        ),
      ],
    );
  }
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({
    required this.businessPhone,
    required this.paymentMethods,
    required this.items,
    required this.total,
    required this.tableNumber,
  });

  final String businessPhone;
  final List<String> paymentMethods;
  final List<CartItem> items;
  final int total;
  final String? tableNumber;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  Future<void> _openCheckout() async {
    final hasBusinessPhone = widget.businessPhone
        .replaceAll(RegExp(r'\D'), '')
        .isNotEmpty;
    if (!hasBusinessPhone) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El WhatsApp del restaurante aún no está configurado.'),
        ),
      );
      return;
    }
    final prepared = await showDialog<bool>(
      context: context,
      builder: (context) => OrderCheckoutDialog(
        businessPhone: widget.businessPhone,
        paymentMethods: widget.paymentMethods,
        items: widget.items,
        total: widget.total,
        tableNumber: widget.tableNumber,
      ),
    );
    if (!mounted || prepared != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pedido listo en WhatsApp. Confirma el envío en la conversación.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 380;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isNarrow ? 14 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen del pedido',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: Text('Total del pedido')),
                Text(
                  formatPrice(widget.total),
                  style: const TextStyle(
                    color: AppConstants.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (widget.tableNumber != null &&
                widget.tableNumber!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppConstants.softOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Pedido desde la mesa ${widget.tableNumber}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openCheckout,
                icon: const Icon(Icons.chat_outlined),
                label: const Text(
                  'Pedir por WhatsApp',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: TextStyle(
                    fontSize: isNarrow ? 13 : 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Elige local o domicilio y completa tus datos. Solo guardamos el historial si verificas tu cuenta de cliente.',
              style: TextStyle(color: AppConstants.mutedInk, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
