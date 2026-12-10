import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/category.dart';
import '../../providers/catalog_provider.dart';

class CategorySection extends StatefulWidget {
  const CategorySection({required this.onSelect, super.key});

  final void Function(String categoryId) onSelect;

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final categories = catalog.categories;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 3,
            scrollbarOrientation: ScrollbarOrientation.bottom,
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  for (var index = 0; index < categories.length; index++) ...[
                    _CategoryItem(
                      category: categories[index],
                      selected:
                          catalog.selectedCategoryId == categories[index].id,
                      onTap: () => widget.onSelect(categories[index].id),
                    ),
                    if (index != categories.length - 1)
                      const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ProductCategory category;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (category.iconKey) {
    'burger' => Icons.lunch_dining,
    'hot_dog' => Icons.kebab_dining,
    'salchipapa' => Icons.fastfood,
    'drink' => Icons.local_drink_outlined,
    'addition' => Icons.add_circle_outline,
    'fries' => Icons.takeout_dining,
    'combo' => Icons.restaurant_menu,
    _ => Icons.fastfood,
  };

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppConstants.ink : AppConstants.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 108,
        height: 88,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppConstants.softOrange : AppConstants.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppConstants.primary : AppConstants.line,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppConstants.softOrange,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, color: color, size: 24),
            ),
            const SizedBox(height: 5),
            Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppConstants.ink,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
