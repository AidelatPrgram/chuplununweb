import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../providers/catalog_provider.dart';
import '../../services/admin_catalog_service.dart';
import '../../services/image_service.dart';
import '../providers/admin_auth_provider.dart';
import '../widgets/admin_scaffold.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  late final AdminCatalogService _service;
  late final Future<void> _seedCatalog;
  late Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _products;
  late Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _categories;

  @override
  void initState() {
    super.initState();
    _service = AdminCatalogService(
      firebaseAvailable: context.read<AdminAuthProvider>().firebaseAvailable,
    );
    _seedCatalog = _service.seedInitialCatalogIfEmpty();
    _reload();
  }

  void _reload() {
    _products = _seedCatalog.then((_) => _service.products());
    _categories = _seedCatalog.then((_) => _service.categories());
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _editProduct({
    QueryDocumentSnapshot<Map<String, dynamic>>? document,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> categories,
  }) async {
    if (categories.isEmpty) {
      _showMessage('Crea primero una categoría para asignar el producto.');
      return;
    }
    final initial = document == null
        ? null
        : Product.fromMap(document.id, document.data());
    final values = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (context) => _ProductFormDialog(
        product: initial,
        categories: categories
            .map((doc) => ProductCategory.fromMap(doc.id, doc.data()))
            .toList(),
      ),
    );
    if (values == null || !mounted) return;
    try {
      await _service.saveProduct(id: document?.id, values: values);
      if (!mounted) return;
      setState(_reload);
      await context.read<CatalogProvider>().load();
      _showMessage(
        document == null ? 'Producto creado.' : 'Producto actualizado.',
      );
    } on Object catch (error) {
      if (mounted) _showMessage('No se pudo guardar el producto: $error');
    }
  }

  Future<void> _deleteProduct(
    QueryDocumentSnapshot<Map<String, dynamic>> product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Quieres eliminar “${product.data()['name']}”?'),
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
    if (confirm != true) return;
    try {
      await _service.deleteProduct(product.id);
      if (!mounted) return;
      setState(_reload);
      _showMessage('Producto eliminado.');
    } on Object catch (error) {
      if (mounted) _showMessage('No se pudo eliminar: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Productos',
      child: FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
        future: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _AdminLoadError(
              message: 'No se pudieron cargar los productos: ${snapshot.error}',
              onRetry: () => setState(_reload),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final documents = snapshot.data!;
          return FutureBuilder<
            List<QueryDocumentSnapshot<Map<String, dynamic>>>
          >(
            future: _categories,
            builder: (context, categorySnapshot) {
              if (categorySnapshot.hasError) {
                return _AdminLoadError(
                  message:
                      'No se pudieron cargar las categorías: ${categorySnapshot.error}',
                  onRetry: () => setState(_reload),
                );
              }
              if (!categorySnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final categories = categorySnapshot.data!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final title = Text(
                          'Productos del menú',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineMedium,
                        );
                      final createButton = FilledButton.icon(
                        onPressed: () => _editProduct(categories: categories),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear producto'),
                      );
                      if (constraints.maxWidth < 560) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            title,
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: createButton,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: title),
                          createButton,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Las imágenes se configuran mediante una URL pública; no se activa Firebase Storage.',
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: documents.isEmpty
                        ? const Center(
                            child: Text(
                              'Aún no hay productos. Crea el primero para publicarlo en el menú.',
                            ),
                          )
                        : ListView.separated(
                            itemCount: documents.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final document = documents[index];
                              final product = Product.fromMap(
                                document.id,
                                document.data(),
                              );
                              final category = _categoryName(
                                categories,
                                product.categoryId,
                              );
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppConstants.softOrange,
                                    foregroundImage:
                                        ImageService()
                                                .parsePublicImageUrl(
                                                  product.imageUrl,
                                                )
                                                ?.isAbsolute ??
                                            false
                                        ? NetworkImage(product.imageUrl)
                                        : null,
                                    child: const Icon(
                                      Icons.fastfood,
                                      color: AppConstants.primary,
                                    ),
                                  ),
                                  title: Text(
                                    product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${formatPrice(product.price)} · '
                                    '${category ?? 'Sin categoría'} · '
                                    '${product.available ? 'Disponible' : 'Agotado'}'
                                    '${product.featured ? ' · Destacado' : ''}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Acciones del producto',
                                    onSelected: (action) {
                                      if (action == 'edit') {
                                        _editProduct(
                                          document: document,
                                          categories: categories,
                                        );
                                      } else {
                                        _deleteProduct(document);
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Modificar producto'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Eliminar producto'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

String? _categoryName(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> categories,
  String id,
) {
  for (final category in categories) {
    if (category.id == id) return category.data()['name'] as String?;
  }
  return null;
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({required this.categories, this.product});

  final List<ProductCategory> categories;
  final Product? product;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _image = TextEditingController(text: widget.product?.imageUrl);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _ingredients = TextEditingController(
    text: widget.product?.ingredients.join(', '),
  );
  late String? _categoryId =
      widget.categories.any(
        (category) => category.id == widget.product?.categoryId,
      )
      ? widget.product!.categoryId
      : widget.categories.first.id;
  late bool _available = widget.product?.available ?? true;
  late bool _featured = widget.product?.featured ?? false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _image.dispose();
    _description.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, Object?>{
      'name': _name.text.trim(),
      'price': int.parse(_price.text.trim()),
      'available': _available,
      'featured': _featured,
      'imageUrl': _image.text.trim(),
      'description': _description.text.trim(),
      'ingredients': _ingredients.text
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList(),
      'categoryId': _categoryId,
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      title: Text(
        widget.product == null ? 'Crear producto' : 'Editar producto',
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: screenSize.height * 0.65,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Escribe el nombre.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Precio en pesos *',
                  ),
                  validator: (value) {
                    final price = int.tryParse((value ?? '').trim());
                    return price == null || price <= 0
                        ? 'Ingresa un precio mayor a cero.'
                        : null;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Categoría *'),
                  items: [
                    for (final category in widget.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: (value) => setState(() => _categoryId = value),
                  validator: (value) =>
                      value == null ? 'Elige una categoría.' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _image,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL de imagen',
                    helperText: 'URL pública http(s); no se suben archivos.',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _description,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _ingredients,
                  decoration: const InputDecoration(
                    labelText: 'Ingredientes separados por coma',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Disponible en el menú'),
                  value: _available,
                  onChanged: (value) => setState(() => _available = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Producto destacado'),
                  value: _featured,
                  onChanged: (value) => setState(() => _featured = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

class _AdminLoadError extends StatelessWidget {
  const _AdminLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: AppConstants.accent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
