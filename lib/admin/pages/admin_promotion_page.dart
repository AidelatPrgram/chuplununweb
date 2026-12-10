import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/promotion.dart';
import '../../providers/catalog_provider.dart';
import '../../services/admin_catalog_service.dart';
import '../../services/catalog_service.dart';
import '../providers/admin_auth_provider.dart';
import '../widgets/admin_scaffold.dart';

class AdminPromotionPage extends StatefulWidget {
  const AdminPromotionPage({super.key});

  @override
  State<AdminPromotionPage> createState() => _AdminPromotionPageState();
}

class _AdminPromotionPageState extends State<AdminPromotionPage> {
  late final AdminCatalogService _adminService;
  late final CatalogService _catalogService;
  late Future<Promotion?> _promotion;

  @override
  void initState() {
    super.initState();
    final firebaseAvailable = context
        .read<AdminAuthProvider>()
        .firebaseAvailable;
    _adminService = AdminCatalogService(firebaseAvailable: firebaseAvailable);
    _catalogService = CatalogService(firebaseAvailable: firebaseAvailable);
    _promotion = _catalogService.fetchPromotion();
  }

  void _reload() => _promotion = _catalogService.fetchPromotion();

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Combo y promoción',
      child: FutureBuilder<Promotion?>(
        future: _promotion,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LoadError(
              message: 'No se pudo cargar la promoción: ${snapshot.error}',
              onRetry: () => setState(_reload),
            );
          }
          if (!snapshot.hasData &&
              snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return _PromotionForm(
            key: ValueKey(snapshot.data?.title ?? 'empty'),
            promotion: snapshot.data,
            onSave: (values) async {
              final catalogProvider = context.read<CatalogProvider>();
              final messenger = ScaffoldMessenger.of(context);
              await _adminService.savePromotion(values);
              if (!mounted) return;
              setState(_reload);
              await catalogProvider.load();
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('Promoción guardada.')),
              );
            },
          );
        },
      ),
    );
  }
}

class _PromotionForm extends StatefulWidget {
  const _PromotionForm({
    required this.promotion,
    required this.onSave,
    super.key,
  });

  final Promotion? promotion;
  final Future<void> Function(Map<String, Object?> values) onSave;

  @override
  State<_PromotionForm> createState() => _PromotionFormState();
}

class _PromotionFormState extends State<_PromotionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.promotion?.title ?? '',
  );
  late final _description = TextEditingController(
    text: widget.promotion?.description ?? '',
  );
  late final _price = TextEditingController(
    text: widget.promotion?.price?.toString() ?? '',
  );
  late final _image = TextEditingController(
    text: widget.promotion?.imageUrl ?? '',
  );
  late bool _active = widget.promotion?.active ?? true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'price': int.parse(_price.text.trim()),
        'imageUrl': _image.text.trim(),
        'active': _active,
      });
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(
          () => _error = 'Firestore rechazó el guardado (${error.code}).',
        );
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = 'No se pudo guardar: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          children: [
            Text(
              'Combo Chuplundun / promoción del día',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'La promoción se muestra en la página y se puede agregar directamente al carrito.',
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del combo *',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Escribe el nombre de la promoción.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                        ),
                      ),
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _image,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'URL pública de imagen',
                          helperText:
                              'Por ahora no se cargan imágenes a Firebase Storage.',
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Mostrar promoción en la página'),
                        value: _active,
                        onChanged: (value) => setState(() => _active = value),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: const TextStyle(color: AppConstants.accent),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: const Text('Guardar promoción'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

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
