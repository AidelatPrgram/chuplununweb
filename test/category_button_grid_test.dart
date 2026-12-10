import 'package:chuplundun_web/models/category.dart';
import 'package:chuplundun_web/public/widgets/category_button_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _categories = [
  ProductCategory(id: 'burgers', name: 'Hamburguesas', iconKey: 'burger'),
  ProductCategory(id: 'dogs', name: 'Perros calientes', iconKey: 'hot_dog'),
  ProductCategory(id: 'fries', name: 'Salchipapas', iconKey: 'salchipapa'),
  ProductCategory(id: 'drinks', name: 'Bebidas', iconKey: 'drink'),
  ProductCategory(id: 'extras', name: 'Adiciones', iconKey: 'addition'),
  ProductCategory(id: 'papas', name: 'Papas', iconKey: 'fries'),
  ProductCategory(id: 'combos', name: 'Combos', iconKey: 'combo'),
];

void main() {
  testWidgets('category buttons have equal size in three rows', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    String? selectedId;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryButtonGrid(
            categories: _categories,
            selectedCategoryId: null,
            onSelect: (id) => selectedId = id,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    expect(tester.getSize(find.byType(GridView)).height, 216);
    for (final category in _categories) {
      expect(
        find.byKey(ValueKey('category-option-${category.id}')),
        findsOneWidget,
      );
    }

    await tester.tap(find.text('Papas'));
    expect(selectedId, 'papas');
  });
}
