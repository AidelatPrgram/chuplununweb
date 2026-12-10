import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/category.dart';
import '../../providers/catalog_provider.dart';
import '../../services/admin_catalog_service.dart';
import '../providers/admin_auth_provider.dart';
import '../widgets/admin_scaffold.dart';

class AdminCategoriesPage extends StatefulWidget {
  const AdminCategoriesPage({super.key});

  @override
  State<AdminCategoriesPage> createState() => _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends State<AdminCategoriesPage> {
  late final AdminCatalogService _service;
  late final Future<void> _seedCatalog;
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

  void _reload() =>
      _categories = _seedCatalog.then((_) => _service.categories());

  void _notify(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editCategory({
    QueryDocumentSnapshot<Map<String, dynamic>>? document,
  }) async {
    final category = document == null
        ? null
        : ProductCategory.fromMap(document.id, document.data());
    final values = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (context) => _CategoryFormDialog(category: category),
    );
    if (values == null || !mounted) return;
    try {
      await _service.saveCategory(id: document?.id, values: values);
      if (!mounted) return;
      setState(_reload);
      await context.read<CatalogProvider>().load();
      _notify(
        document == null ? 'Categoría creada.' : 'Categoría actualizada.',
      );
    } on Object catch (error) {
      if (mounted) _notify('No se pudo guardar la categoría: $error');
    }
  }

  Future<void> _deleteCategory(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: Text(
          '¿Quieres eliminar “${document.data()['name']}”? '
          'No se puede eliminar si todavía tiene productos.',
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
    if (confirmed != true) return;
    try {
      await _service.deleteCategory(document.id);
      if (!mounted) return;
      setState(_reload);
      await context.read<CatalogProvider>().load();
      _notify('Categoría eliminada.');
    } on Object catch (error) {
      if (mounted) _notify('No se pudo eliminar: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Categorías',
      child: FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _CategoryError(
              message: 'No se pudieron leer las categorías: ${snapshot.error}',
              onRetry: () => setState(_reload),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final documents = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final title = Text(
                      'Categorías del menú',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium,
                    );
                  final createButton = FilledButton.icon(
                    onPressed: _editCategory,
                    icon: const Icon(Icons.add),
                    label: const Text('Crear categoría'),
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
                    children: [Expanded(child: title), createButton],
                  );
                },
              ),
              const SizedBox(height: 18),
              Expanded(
                child: documents.isEmpty
                    ? const Center(
                        child: Text('Crea categorías para organizar el menú.'),
                      )
                    : ListView.separated(
                        itemCount: documents.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final document = documents[index];
                          final category = ProductCategory.fromMap(
                            document.id,
                            document.data(),
                          );
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppConstants.softOrange,
                                child: Icon(
                                  _categoryIcon(category.iconKey),
                                  color: AppConstants.primary,
                                ),
                              ),
                              title: Text(
                                category.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                'Orden: ${category.displayOrder} · '
                                '${category.available ? 'Visible' : 'Oculta'}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'Acciones de la categoría',
                                onSelected: (action) {
                                  if (action == 'edit') {
                                    _editCategory(document: document);
                                  } else {
                                    _deleteCategory(document);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Modificar categoría'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Eliminar categoría'),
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
      ),
    );
  }
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({this.category});

  final ProductCategory? category;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _image = TextEditingController(
    text: widget.category?.imageUrl ?? '',
  );
  late final _order = TextEditingController(
    text: (widget.category?.displayOrder ?? 0).toString(),
  );
  late String _iconKey = _icons.containsKey(widget.category?.iconKey)
      ? widget.category!.iconKey
      : 'burger';
  late bool _available = widget.category?.available ?? true;

  static const _icons = <String, (String, IconData)>{
    'burger': ('Hamburguesas', Icons.lunch_dining),
    'hot_dog': ('Perros calientes', Icons.kebab_dining),
    'salchipapa': ('Salchipapas', Icons.fastfood),
    'drink': ('Bebidas', Icons.local_drink_outlined),
    'addition': ('Adiciones', Icons.add_circle_outline),
    'fries': ('Papas', Icons.takeout_dining),
    'combo': ('Combos', Icons.restaurant_menu),
  };

  @override
  void dispose() {
    _name.dispose();
    _image.dispose();
    _order.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, Object?>{
      'name': _name.text.trim(),
      'imageUrl': _image.text.trim(),
      'displayOrder': int.parse(_order.text.trim()),
      'iconKey': _iconKey,
      'available': _available,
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
        widget.category == null ? 'Crear categoría' : 'Editar categoría',
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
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
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _iconKey,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Icono'),
                  items: [
                    for (final entry in _icons.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Row(
                          children: [
                            Icon(entry.value.$2, color: AppConstants.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.value.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _iconKey = value ?? _iconKey),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _image,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL pública de imagen (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _order,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Orden de visualización',
                  ),
                  validator: (value) =>
                      int.tryParse((value ?? '').trim()) == null
                      ? 'Escribe un orden numérico.'
                      : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mostrar en el menú'),
                  value: _available,
                  onChanged: (value) => setState(() => _available = value),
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

class _CategoryError extends StatelessWidget {
  const _CategoryError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      ],
    ),
  );
}
