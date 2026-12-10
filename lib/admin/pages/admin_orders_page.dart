import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_order.dart';
import '../../services/customer_service.dart';
import '../widgets/admin_scaffold.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  Future<List<CustomerOrder>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orders ??= context.read<CustomerService>().fetchOrders();
  }

  Future<void> _deleteOrder(CustomerOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar pedido'),
        content: const Text('El pedido se borrará del historial del cliente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<CustomerService>().deleteOrder(order.id);
      if (!mounted) return;
      setState(() => _orders = context.read<CustomerService>().fetchOrders());
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo eliminar el pedido (${error.code}).'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Pedidos',
      child: FutureBuilder<List<CustomerOrder>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'No se pudieron cargar los pedidos: ${snapshot.error}',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!;
          if (orders.isEmpty) {
            return const Center(
              child: Text('Todavía no hay pedidos de clientes registrados.'),
            );
          }
          return ListView.builder(
            itemCount: orders.length + 4,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  'Historial de pedidos (${orders.length})',
                  style: Theme.of(context).textTheme.headlineSmall,
                );
              }
              if (index == 1) return const SizedBox(height: 8);
              if (index == 2) {
                return const Text(
                  'Los pedidos se registran antes de abrir WhatsApp y no se consideran confirmados hasta que el cliente envíe el mensaje.',
                );
              }
              if (index == 3) return const SizedBox(height: 18);

              final order = orders[index - 4];
              return Card(
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppConstants.primary,
                  ),
                  title: Text(
                    '${order.customerName} · ${formatPrice(order.total)}',
                  ),
                  subtitle: Text(
                    '${order.customerEmail} · ${order.orderType} · ${_formatDate(order.createdAt)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Eliminar pedido',
                    onPressed: () => _deleteOrder(order),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppConstants.accent,
                    ),
                  ),
                  children: [
                    for (final item in order.items)
                      ListTile(
                        dense: true,
                        title: Text('${item.name} × ${item.quantity}'),
                        subtitle: Text(
                          '${formatPrice(item.unitPrice)} c/u · Subtotal ${formatPrice(item.subtotal)}',
                        ),
                      ),
                    ListTile(
                      title: Text(
                        'WhatsApp: ${order.customerPhone}\n'
                        'Pago: ${order.paymentMethod}\n'
                        'Estado: Preparado para WhatsApp (no confirmado)'
                        '${order.deliveryAddress == null ? '' : '\nDirección: ${order.deliveryAddress}'}'
                        '${order.tableNumber == null ? '' : '\nMesa: ${order.tableNumber}'}',
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Fecha pendiente';
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}
