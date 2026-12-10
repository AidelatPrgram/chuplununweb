import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../models/category.dart';

class CategoryButtonGrid extends StatelessWidget {
  const CategoryButtonGrid({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelect,
    this.includeAll = false,
    super.key,
  });

  final List<ProductCategory> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelect;
  final bool includeAll;

  @override
  Widget build(BuildContext context) {
    final itemCount = categories.length + (includeAll ? 1 : 0);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: GridView.builder(
          itemCount: itemCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 68,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemBuilder: (context, index) {
            final isAll = includeAll && index == 0;
            final categoryIndex = index - (includeAll ? 1 : 0);
            final category = isAll ? null : categories[categoryIndex];
            final id = category?.id;
            final label = category?.name ?? 'Todo';
            final selected = selectedCategoryId == id;
            return _CategoryButton(
              key: ValueKey('category-option-${id ?? 'all'}'),
              label: label,
              icon: category == null
                  ? Icons.grid_view_rounded
                  : _categoryIcon(category.iconKey),
              selected: selected,
              onTap: () => onSelect(id),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppConstants.ink : AppConstants.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Ver $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: selected ? AppConstants.softOrange : AppConstants.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppConstants.primary : AppConstants.line,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppConstants.softOrange,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: foreground, size: 18),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppConstants.ink,
                  fontSize: 10,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(String key) => switch (key) {
  'burger' => Icons.lunch_dining,
  'hot_dog' => Icons.kebab_dining,
  'salchipapa' => Icons.fastfood,
  'drink' => Icons.local_drink_outlined,
  'addition' => Icons.add_circle_outline,
  'fries' => Icons.takeout_dining,
  'combo' => Icons.restaurant_menu,
  _ => Icons.fastfood,
};
