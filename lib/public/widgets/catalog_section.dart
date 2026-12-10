import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/catalog_provider.dart';
import 'category_button_grid.dart';
import 'product_card.dart';
import 'section_heading.dart';

class CatalogSection extends StatelessWidget {
  const CatalogSection({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Recién preparado',
                title: 'Nuestro menú',
                subtitle: 'Elige del menú oficial y agrégalo al carrito.',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final uri = Uri.base.resolve(
                      'assets/assets/chuplundun_menu.pdf',
                    );
                    final opened = await launchUrl(
                      uri,
                      webOnlyWindowName: '_blank',
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No se pudo abrir la carta en PDF.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Ver carta PDF'),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                onChanged: catalog.search,
                decoration: const InputDecoration(
                  hintText: 'Buscar por producto o ingrediente',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 14),
              CategoryButtonGrid(
                categories: catalog.categories,
                selectedCategoryId: catalog.selectedCategoryId,
                includeAll: true,
                onSelect: catalog.selectCategory,
              ),
              const SizedBox(height: 24),
              if (catalog.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (catalog.visibleProducts.isEmpty)
                const _EmptyCatalog()
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1000
                        ? 3
                        : constraints.maxWidth >= 640
                        ? 2
                        : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: catalog.visibleProducts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisExtent: 194,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 18,
                      ),
                      itemBuilder: (context, index) =>
                          ProductCard(product: catalog.visibleProducts[index]),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: AppConstants.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppConstants.line),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off, color: AppConstants.mutedInk, size: 32),
          SizedBox(height: 10),
          Text('No encontramos productos con esa búsqueda.'),
        ],
      ),
    );
  }
}
