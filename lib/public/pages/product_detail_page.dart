import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../widgets/product_image.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final matches = catalog.products.where((item) => item.id == productId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producto')),
        body: const Center(child: Text('Este producto ya no está disponible.')),
      );
    }
    final product = matches.first;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del producto'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 700;
                final image = ProductImage(
                  imageUrl: product.imageUrl,
                  height: compact ? 300 : 500,
                  borderRadius: 24,
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        color: AppConstants.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (product.ingredients.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const Text(
                        'INGREDIENTES',
                        style: TextStyle(
                          color: AppConstants.mutedInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(product.ingredients.join(' · ')),
                    ],
                    const SizedBox(height: 30),
                    FilledButton.icon(
                      onPressed: product.available
                          ? () {
                              context.read<CartProvider>().add(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Producto agregado al carrito'),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(
                        product.available
                            ? 'Agregar al carrito'
                            : 'No disponible',
                      ),
                    ),
                  ],
                );
                return compact
                    ? ListView(
                        children: [image, const SizedBox(height: 28), details],
                      )
                    : Row(
                        children: [
                          Expanded(child: image),
                          const SizedBox(width: 50),
                          Expanded(child: details),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }
}
