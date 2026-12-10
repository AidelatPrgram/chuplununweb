import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import 'product_image.dart';

class PromotionSection extends StatelessWidget {
  const PromotionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final promotion = catalog.promotion;
    if (promotion == null || !promotion.active) return const SizedBox.shrink();
    final product = catalog.promotionProduct;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 900;
    final compactHeight = width < 560 ? 225.0 : 198.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppConstants.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: compact
                ? SizedBox(
                    width: double.infinity,
                    height: compactHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            if (promotion.imageUrl.isNotEmpty)
                              Positioned(
                                top: 0,
                                right: 0,
                                bottom: 0,
                                width: constraints.maxWidth * .43,
                                child: ProductImage(
                                  imageUrl: promotion.imageUrl,
                                  height: compactHeight,
                                  borderRadius: 0,
                                ),
                              ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      AppConstants.primary,
                                      AppConstants.primary.withValues(
                                        alpha: .94,
                                      ),
                                      AppConstants.primary.withValues(
                                        alpha: .42,
                                      ),
                                      AppConstants.primary.withValues(
                                        alpha: .08,
                                      ),
                                    ],
                                    stops: const [0, .48, .76, 1],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: SizedBox(
                                width: constraints.maxWidth * .66,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _PromotionCopy(
                                      title: promotion.title,
                                      description: promotion.description,
                                      price: promotion.price,
                                      canAdd: product != null,
                                      compact: true,
                                    ),
                                    if (product != null)
                                      _AddPromotionButton(product: product),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  )
                : Stack(
                    children: [
                      Positioned(
                        right: -20,
                        top: -50,
                        child: Icon(
                          Icons.local_fire_department,
                          color: Colors.white.withValues(alpha: .12),
                          size: 260,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: _PromotionCopy(
                                title: promotion.title,
                                description: promotion.description,
                                price: promotion.price,
                                canAdd: product != null,
                              ),
                            ),
                            if (promotion.imageUrl.isNotEmpty) ...[
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 4,
                                child: ProductImage(
                                  imageUrl: promotion.imageUrl,
                                  height: 220,
                                  borderRadius: 18,
                                ),
                              ),
                            ],
                            if (product != null) ...[
                              const SizedBox(width: 18),
                              _AddPromotionButton(product: product),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _PromotionCopy extends StatelessWidget {
  const _PromotionCopy({
    required this.title,
    required this.description,
    required this.price,
    required this.canAdd,
    this.compact = false,
  });

  final String title;
  final String description;
  final int? price;
  final bool canAdd;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PROMOCIÓN DEL DÍA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.6,
          ),
        ),
        SizedBox(height: compact ? 6 : 10),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontSize: compact ? 22 : 34,
          ),
        ),
        SizedBox(height: compact ? 4 : 8),
        Text(
          description,
          maxLines: compact ? 2 : null,
          overflow: compact ? TextOverflow.ellipsis : null,
          style: const TextStyle(color: Colors.white70),
        ),
        if (price != null) ...[
          SizedBox(height: compact ? 6 : 12),
          Text(
            formatPrice(price!),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
        if (!canAdd)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'El precio de la promoción está pendiente.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _AddPromotionButton extends StatelessWidget {
  const _AddPromotionButton({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () {
        context.read<CartProvider>().add(product);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promoción agregada al carrito')),
        );
      },
      icon: const Icon(Icons.add_shopping_cart),
      label: const Text('Agregar combo'),
      style: FilledButton.styleFrom(
        backgroundColor: AppConstants.charcoal,
        foregroundColor: Colors.white,
      ),
    );
  }
}
