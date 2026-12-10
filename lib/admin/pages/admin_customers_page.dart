import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_order.dart';
import '../../models/customer_profile.dart';
import '../../services/customer_service.dart';
import '../widgets/admin_scaffold.dart';

class AdminCustomersPage extends StatefulWidget {
  const AdminCustomersPage({super.key});

  @override
  State<AdminCustomersPage> createState() => _AdminCustomersPageState();
}

class _AdminCustomersPageState extends State<AdminCustomersPage> {
  Future<List<CustomerProfile>>? _customers;
  final Map<String, Future<List<CustomerOrder>>> _customerOrders = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _customers ??= context.read<CustomerService>().fetchCustomers();
  }

  Future<void> _deleteCustomer(CustomerProfile customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cliente e historial'),
        content: Text(
          'Se eliminarán el perfil de ${customer.name} y sus pedidos guardados. Esta acción no se puede deshacer.',
        ),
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
      await context.read<CustomerService>().deleteCustomerAndOrders(
        customer.uid,
      );
      if (!mounted) return;
      _customerOrders.remove(customer.uid);
      setState(() {
        _customers = context.read<CustomerService>().fetchCustomers();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cliente e historial eliminados.')),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo eliminar el cliente (${error.code}).'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Clientes',
      child: FutureBuilder<List<CustomerProfile>>(
        future: _customers,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LoadError(message: '${snapshot.error}');
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final customers = snapshot.data!;
          final service = context.read<CustomerService>();
          if (customers.isEmpty) {
            return const Center(
              child: Text('Todavía no hay clientes registrados.'),
            );
          }
          return ListView.builder(
            itemCount: customers.length + 4,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  'Clientes registrados (${customers.length})',
                  style: Theme.of(context).textTheme.headlineSmall,
                );
              }
              if (index == 1) return const SizedBox(height: 8);
              if (index == 2) {
                return const Text(
                  'Abre cada cliente para revisar los pedidos que dejó preparados.',
                );
              }
              if (index == 3) return const SizedBox(height: 18);

              final customer = customers[index - 4];
              return Card(
                child: ExpansionTile(
                  onExpansionChanged: (expanded) {
                    if (expanded &&
                        !_customerOrders.containsKey(customer.uid)) {
                      setState(() {
                        _customerOrders[customer.uid] = service.fetchOrders(
                          customerUid: customer.uid,
                        );
                      });
                    }
                  },
                  leading: const CircleAvatar(
                    backgroundColor: AppConstants.softOrange,
                    child: Icon(
                      Icons.person_outline,
                      color: AppConstants.primary,
                    ),
                  ),
                  title: Text(customer.name),
                  subtitle: Text(
                    '${customer.email}\nWhatsApp: ${customer.whatsapp}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Eliminar cliente e historial',
                    onPressed: () => _deleteCustomer(customer),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppConstants.accent,
                    ),
                  ),
                  children: [
                    if (_customerOrders[customer.uid] == null)
                      const ListTile(
                        title: Text('Cargando pedidos al abrir este cliente.'),
                      )
                    else
                      FutureBuilder<List<CustomerOrder>>(
                        future: _customerOrders[customer.uid],
                        builder: (context, ordersSnapshot) {
                          if (ordersSnapshot.hasError) {
                            return _LoadError(
                              message: '${ordersSnapshot.error}',
                            );
                          }
                          if (!ordersSnapshot.hasData) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            );
                          }
                          final orders = ordersSnapshot.data!;
                          if (orders.isEmpty) {
                            return const ListTile(
                              title: Text('Este cliente aún no tiene pedidos.'),
                            );
                          }
                          return Column(
                            children: [
                              for (final order in orders)
                                _OrderSummary(order: order),
                            ],
                          );
                        },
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
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: const Icon(Icons.receipt_long_outlined),
      title: Text('${order.orderType} · ${formatPrice(order.total)}'),
      subtitle: Text(
        '${order.items.length} productos · ${order.paymentMethod} · Preparado, no confirmado',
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
        if (order.deliveryAddress != null)
          ListTile(
            dense: true,
            leading: const Icon(Icons.location_on_outlined),
            title: Text(order.deliveryAddress!),
          ),
        if (order.tableNumber != null)
          ListTile(
            dense: true,
            leading: const Icon(Icons.table_bar_outlined),
            title: Text('Mesa ${order.tableNumber}'),
          ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('No se pudieron cargar los datos: $message'),
      ),
    );
  }
}
