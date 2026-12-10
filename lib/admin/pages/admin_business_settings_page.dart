import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/business_settings.dart';
import '../../providers/catalog_provider.dart';
import '../../services/admin_catalog_service.dart';
import '../../services/catalog_service.dart';
import '../providers/admin_auth_provider.dart';
import '../widgets/admin_scaffold.dart';

class AdminBusinessSettingsPage extends StatefulWidget {
  const AdminBusinessSettingsPage({super.key});

  @override
  State<AdminBusinessSettingsPage> createState() =>
      _AdminBusinessSettingsPageState();
}

class _AdminBusinessSettingsPageState extends State<AdminBusinessSettingsPage> {
  late final AdminCatalogService _adminService;
  late final CatalogService _catalogService;
  late Future<BusinessSettings?> _settings;

  @override
  void initState() {
    super.initState();
    final firebaseAvailable = context
        .read<AdminAuthProvider>()
        .firebaseAvailable;
    _adminService = AdminCatalogService(firebaseAvailable: firebaseAvailable);
    _catalogService = CatalogService(firebaseAvailable: firebaseAvailable);
    _settings = _catalogService.fetchSettings();
  }

  void _reload() => _settings = _catalogService.fetchSettings();

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Configuración del negocio',
      child: FutureBuilder<BusinessSettings?>(
        future: _settings,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _SettingsLoadError(
              message: 'No se pudo leer la configuración: ${snapshot.error}',
              onRetry: () => setState(_reload),
            );
          }
          if (!snapshot.hasData &&
              snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return _BusinessSettingsForm(
            key: ValueKey(snapshot.data?.whatsappNumber ?? 'empty'),
            settings: snapshot.data ?? const BusinessSettings(),
            onSave: (values) async {
              final catalogProvider = context.read<CatalogProvider>();
              final messenger = ScaffoldMessenger.of(context);
              await _adminService.saveSettings(values);
              if (!mounted) return;
              setState(_reload);
              await catalogProvider.load();
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('Configuración guardada.')),
              );
            },
          );
        },
      ),
    );
  }
}

class _BusinessSettingsForm extends StatefulWidget {
  const _BusinessSettingsForm({
    required this.settings,
    required this.onSave,
    super.key,
  });

  final BusinessSettings settings;
  final Future<void> Function(Map<String, Object?> values) onSave;

  @override
  State<_BusinessSettingsForm> createState() => _BusinessSettingsFormState();
}

class _BusinessSettingsFormState extends State<_BusinessSettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.settings.businessName);
  late final _whatsapp = TextEditingController(
    text: widget.settings.whatsappNumber,
  );
  late final _logo = TextEditingController(text: widget.settings.logoUrl);
  late final _address = TextEditingController(text: widget.settings.address);
  late final _description = TextEditingController(
    text: widget.settings.description,
  );
  late final _hours = TextEditingController(
    text: _mapAsLines(widget.settings.hours),
  );
  late final _socials = TextEditingController(
    text: _mapAsLines(widget.settings.socialLinks),
  );
  late final _paymentMethods = TextEditingController(
    text: widget.settings.paymentMethods.join(', '),
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _whatsapp.dispose();
    _logo.dispose();
    _address.dispose();
    _description.dispose();
    _hours.dispose();
    _socials.dispose();
    _paymentMethods.dispose();
    super.dispose();
  }

  String _mapAsLines(Map<String, String> values) =>
      values.entries.map((entry) => '${entry.key}=${entry.value}').join('\n');

  Map<String, String> _linesAsMap(String value) {
    final result = <String, String>{};
    for (final line in value.split('\n')) {
      final separator = line.indexOf('=');
      if (separator <= 0) continue;
      final key = line.substring(0, separator).trim();
      final item = line.substring(separator + 1).trim();
      if (key.isNotEmpty && item.isNotEmpty) result[key] = item;
    }
    return result;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final methods = _paymentMethods.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    try {
      await widget.onSave({
        'businessName': _name.text.trim(),
        'whatsappNumber': _whatsapp.text.trim(),
        'logoUrl': _logo.text.trim(),
        'address': _address.text.trim(),
        'description': _description.text.trim(),
        'hours': _linesAsMap(_hours.text),
        'socialLinks': _linesAsMap(_socials.text),
        'paymentMethods': methods,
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
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          children: [
            Text(
              'Información del restaurante',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Esta información se guarda en web_settings/public y se usa en la tienda y en el checkout.',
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
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del negocio *',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Escribe el nombre del negocio.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _whatsapp,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp del restaurante *',
                          helperText:
                              'Incluye código de país, por ejemplo 57...',
                        ),
                        validator: (value) {
                          final digits = (value ?? '').replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          return digits.length < 10
                              ? 'Ingresa un número válido con indicativo de país.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _paymentMethods,
                        decoration: const InputDecoration(
                          labelText: 'Métodos de pago',
                          helperText: 'Separados por coma.',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Configura al menos un método de pago.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _logo,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'URL pública del logo',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _address,
                        decoration: const InputDecoration(
                          labelText: 'Dirección del negocio',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _hours,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Horarios',
                          helperText: 'Una línea por día, formato Día=Horario.',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _socials,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Redes sociales',
                          helperText: 'Una línea por red, formato Nombre=URL.',
                          alignLabelWithHint: true,
                        ),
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
                          label: const Text('Guardar configuración'),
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

class _SettingsLoadError extends StatelessWidget {
  const _SettingsLoadError({required this.message, required this.onRetry});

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
