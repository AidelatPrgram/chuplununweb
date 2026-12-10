import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/customer_auth_provider.dart';
import '../widgets/google_sign_in_button.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  String? _syncedUid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<CustomerAuthProvider>();
    final user = auth.user;
    if (_syncedUid != user?.uid) {
      _syncedUid = user?.uid;
      _nameController.text = auth.profile?.name ?? user?.displayName ?? '';
      _whatsappController.text = auth.profile?.whatsapp ?? '';
    } else if (auth.profile != null &&
        _nameController.text != auth.profile!.name) {
      _nameController.text = auth.profile!.name;
      _whatsappController.text = auth.profile!.whatsapp;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    await context.read<CustomerAuthProvider>().signInWithGoogle();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<CustomerAuthProvider>().saveProfile(
      name: _nameController.text,
      whatsapp: _whatsappController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<CustomerAuthProvider>();
    final user = auth.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Área de clientes')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.person_pin_circle_outlined,
                      color: AppConstants.primary,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Regístrate como cliente',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Usaremos tu Gmail para asociar tus pedidos y tu WhatsApp para que el restaurante pueda contactarte.',
                      textAlign: TextAlign.center,
                    ),
                    if (auth.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      _Notice(message: auth.errorMessage!),
                    ],
                    if (!auth.firebaseAvailable) ...[
                      const SizedBox(height: 20),
                      const _Notice(
                        message:
                            'El registro requiere conexión con Firebase y está temporalmente indisponible.',
                      ),
                    ] else if (user == null) ...[
                      const SizedBox(height: 24),
                      GoogleSignInButton(
                        onPressed: _signIn,
                        isLoading: auth.status == CustomerAuthStatus.checking,
                        label: 'Continuar con Google',
                      ),
                    ] else ...[
                      const SizedBox(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.verified_user_outlined),
                        title: Text(user.email ?? 'Cuenta Google'),
                        subtitle: const Text('Correo verificado por Google'),
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Nombre completo',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Escribe tu nombre.'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _whatsappController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'WhatsApp',
                                hintText: 'Ej. 300 123 4567',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (value) {
                                final digits = (value ?? '').replaceAll(
                                  RegExp(r'\D'),
                                  '',
                                );
                                return digits.length < 7
                                    ? 'Escribe un WhatsApp válido.'
                                    : null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: auth.status == CustomerAuthStatus.checking
                            ? null
                            : _saveProfile,
                        child: Text(
                          auth.profile == null
                              ? 'Guardar registro'
                              : 'Actualizar mis datos',
                        ),
                      ),
                      if (auth.profile != null) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: auth.signOut,
                          icon: const Icon(Icons.logout),
                          label: const Text('Cerrar sesión'),
                        ),
                      ],
                    ],
                    const SizedBox(height: 18),
                    const Text(
                      'Tus datos de cliente y pedidos asociados se conservarán hasta que el restaurante los elimine. Los pedidos por WhatsApp solo quedan preparados; el envío lo confirmas tú.',
                      style: TextStyle(
                        color: AppConstants.mutedInk,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppConstants.softOrange,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }
}
