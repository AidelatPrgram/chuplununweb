import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/catalog_provider.dart';
import '../widgets/admin_scaffold.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return AdminScaffold(
      title: 'Resumen',
      child: ListView(
        children: [
          Text('¡Hola!', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text('Administra el contenido de tu página comercial.'),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _MetricCard(
                label: 'Productos visibles',
                value: '${catalog.products.length}',
              ),
              _MetricCard(
                label: 'Categorías',
                value: '${catalog.categories.length}',
              ),
              _MetricCard(
                label: 'Estado del catálogo',
                value: catalog.notice == null ? 'Conectado' : 'Demo',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: AppConstants.primary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Los clientes y sus pedidos se guardan en colecciones web_* separadas. El panel solo muestra pedidos preparados para WhatsApp; el cliente debe confirmar el envío.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppConstants.mutedInk)),
              const SizedBox(height: 10),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}
