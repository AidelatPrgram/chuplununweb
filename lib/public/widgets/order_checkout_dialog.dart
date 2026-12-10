import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/cart_item.dart';
import '../../models/customer_profile.dart';
import '../../providers/customer_auth_provider.dart';
import '../../services/customer_service.dart';
import '../../services/order_service.dart';
import 'google_sign_in_button.dart';
import 'order_packing_animation_dialog.dart';

enum _OrderMode { inRestaurant, delivery }

class OrderCheckoutDialog extends StatefulWidget {
  const OrderCheckoutDialog({
    required this.businessPhone,
    required this.paymentMethods,
    required this.items,
    required this.total,
    this.tableNumber,
    super.key,
  });

  final String businessPhone;
  final List<String> paymentMethods;
  final List<CartItem> items;
  final int total;
  final String? tableNumber;

  @override
  State<OrderCheckoutDialog> createState() => _OrderCheckoutDialogState();
}

class _OrderCheckoutDialogState extends State<OrderCheckoutDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _orderService = OrderService();

  _OrderMode? _mode;
  String _customerType = 'guest';
  CustomerProfile? _registeredProfile;
  bool _registeredVerified = false;
  bool _skipHistory = false;
  bool _historySaveFailed = false;
  bool _isVerifyingGoogle = false;
  String? _paymentMethod;
  String? _message;
  String? _errorMessage;
  bool _isPreparing = false;

  @override
  void initState() {
    super.initState();
    if (widget.tableNumber != null && widget.tableNumber!.trim().isNotEmpty) {
      _mode = _OrderMode.inRestaurant;
    }
    if (widget.paymentMethods.isNotEmpty) {
      _paymentMethod = widget.paymentMethods.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _selectCustomerType(String? value) {
    if (value == null) return;
    setState(() {
      _customerType = value;
      _registeredVerified = false;
      _historySaveFailed = false;
      _skipHistory = false;
      _registeredProfile = null;
      if (value == 'registered') {
        final profile = context.read<CustomerAuthProvider>().profile;
        if (profile != null) {
          _emailController.text = profile.email;
          _applyRegisteredProfile(profile);
        }
      } else {
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
      }
    });
  }

  void _applyRegisteredProfile(CustomerProfile profile) {
    _registeredProfile = profile;
    _registeredVerified = true;
    _nameController.text = profile.name;
    _phoneController.text = profile.whatsapp;
  }

  Future<void> _verifyRegisteredCustomer() async {
    final email = _emailController.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(
        () => _errorMessage = 'Escribe el Gmail con el que te registraste.',
      );
      return;
    }

    final auth = context.read<CustomerAuthProvider>();
    var profile = auth.profile;
    if (profile == null || profile.email.toLowerCase() != email) {
      setState(() {
        _isVerifyingGoogle = true;
        _errorMessage = null;
      });
      try {
        await auth.signInWithGoogle();
      } finally {
        if (mounted) setState(() => _isVerifyingGoogle = false);
      }
      if (!mounted) return;
      profile = auth.profile;
    }
    if (profile == null || profile.email.toLowerCase() != email) {
      setState(() {
        _registeredVerified = false;
        _registeredProfile = null;
        _errorMessage =
            auth.errorMessage ??
            'No se encontró un registro para ese Gmail. Regístrate primero desde Cliente.';
      });
      return;
    }
    setState(() {
      _errorMessage = null;
      _applyRegisteredProfile(profile!);
    });
  }

  Future<void> _prepareOrder() async {
    if (_mode == null || !_formKey.currentState!.validate()) return;
    if (_customerType == 'registered' &&
        (!_registeredVerified || _registeredProfile == null)) {
      setState(() {
        _errorMessage = 'Verifica tu Gmail para asociar el pedido a tu cuenta.';
      });
      return;
    }
    setState(() {
      _isPreparing = true;
      _errorMessage = null;
    });
    final methods = widget.paymentMethods.isEmpty
        ? const ['Efectivo', 'Transferencia', 'Tarjeta']
        : widget.paymentMethods;
    final paymentMethod =
        _paymentMethod != null && methods.contains(_paymentMethod)
        ? _paymentMethod!
        : methods.first;
    final message = _orderService.buildMessage(
      customerName: _nameController.text.trim(),
      customerPhone: _phoneController.text.trim(),
      orderType: _mode == _OrderMode.delivery ? 'Domicilio' : 'En el local',
      paymentMethod: paymentMethod,
      items: widget.items,
      total: widget.total,
      deliveryAddress: _mode == _OrderMode.delivery
          ? _addressController.text.trim()
          : null,
      tableNumber: _mode == _OrderMode.inRestaurant ? widget.tableNumber : null,
    );
    try {
      final customer = _registeredProfile;
      if (_customerType == 'registered' && customer != null && !_skipHistory) {
        await context.read<CustomerService>().saveOrder(
          customer: customer,
          orderType: _mode == _OrderMode.delivery ? 'Domicilio' : 'En el local',
          paymentMethod: paymentMethod,
          items: widget.items,
          total: widget.total,
          deliveryAddress: _mode == _OrderMode.delivery
              ? _addressController.text.trim()
              : null,
          tableNumber: _mode == _OrderMode.inRestaurant
              ? widget.tableNumber
              : null,
        );
      }
      await Clipboard.setData(ClipboardData(text: message));
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder: (context) => const OrderPackingAnimationDialog(),
      );
      if (!mounted) return;
      final launched = await _orderService.launchOrder(
        widget.businessPhone,
        message,
      );
      if (!mounted) return;
      if (launched) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _message = message;
          _errorMessage =
              'No se pudo abrir WhatsApp. Copia el mensaje y envíalo al restaurante.';
          _isPreparing = false;
        });
      }
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() {
        _historySaveFailed = true;
        _errorMessage =
            'No se pudo guardar el pedido en el historial (${error.code}). '
            'Puedes continuar sin asociarlo a tu cuenta.';
        _isPreparing = false;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _historySaveFailed = true;
        _errorMessage =
            '${error.message} Puedes continuar sin asociar el pedido a tu cuenta.';
        _isPreparing = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = message;
        _errorMessage =
            'No se pudo abrir WhatsApp: ${error.message ?? error.code}. '
            'El pedido está listo para copiar.';
        _isPreparing = false;
      });
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            error.message?.toString() ??
            'Configura el número de WhatsApp del restaurante.';
        _isPreparing = false;
      });
    }
  }

  Future<void> _continueWithoutHistory() async {
    setState(() {
      _skipHistory = true;
      _historySaveFailed = false;
    });
    await _prepareOrder();
  }

  Future<void> _copyMessage() async {
    final message = _message;
    if (message == null) return;
    await Clipboard.setData(ClipboardData(text: message));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mensaje del pedido copiado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 380;
    final methods = widget.paymentMethods.isEmpty
        ? const ['Efectivo', 'Transferencia', 'Tarjeta']
        : widget.paymentMethods;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 780),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            isNarrow ? 16 : 22,
            16,
            isNarrow ? 16 : 22,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Cerrar',
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close),
                ),
              ),
              Center(
                child: Image.asset(
                  'assets/images/order_box.png',
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.takeout_dining,
                    color: AppConstants.primary,
                    size: 70,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: .12),
              ),
              const SizedBox(height: 8),
              Text(
                'Arma tu pedido',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(fontSize: 30),
              ),
              const SizedBox(height: 5),
              Text(
                'Pedido: ${formatPrice(widget.total)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppConstants.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '¿Dónde vas a disfrutar tu pedido?',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ModeButton(
                      icon: Icons.storefront_outlined,
                      title: 'Estoy en el local',
                      selected: _mode == _OrderMode.inRestaurant,
                      onTap: () => setState(() {
                        _mode = _OrderMode.inRestaurant;
                        _errorMessage = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeButton(
                      icon: Icons.delivery_dining,
                      title: 'Domicilio',
                      selected: _mode == _OrderMode.delivery,
                      onTap: () => setState(() {
                        _mode = _OrderMode.delivery;
                        _errorMessage = null;
                      }),
                    ),
                  ),
                ],
              ),
              if (widget.tableNumber != null &&
                  widget.tableNumber!.trim().isNotEmpty &&
                  _mode == _OrderMode.inRestaurant) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.softOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Pedido desde la mesa ${widget.tableNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (_mode == null)
                const Text(
                  'Selecciona si estás en el local o quieres domicilio.',
                  style: TextStyle(color: AppConstants.mutedInk),
                )
              else
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        readOnly: _registeredVerified,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del cliente *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Escribe el nombre del cliente.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: methods.contains(_paymentMethod)
                            ? _paymentMethod
                            : methods.first,
                        decoration: const InputDecoration(
                          labelText: 'Método de pago *',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        items: [
                          for (final method in methods)
                            DropdownMenuItem(
                              value: method,
                              child: Text(method),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _paymentMethod = value),
                        validator: (value) => value == null
                            ? 'Selecciona el método de pago.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        readOnly: _registeredVerified,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp del cliente *',
                          hintText: 'Ej. 300 123 4567',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          final digits = (value ?? '').replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          return digits.length < 7
                              ? 'Ingresa un WhatsApp válido.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _customerType,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de cliente',
                          prefixIcon: Icon(Icons.person_search_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'guest',
                            child: Text('Cliente nuevo'),
                          ),
                          DropdownMenuItem(
                            value: 'registered',
                            child: Text('Soy cliente registrado'),
                          ),
                        ],
                        onChanged: _selectCustomerType,
                      ),
                      if (_customerType == 'registered') ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Gmail de registro *',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          validator: (value) {
                            if (_customerType != 'registered') return null;
                            final email = (value ?? '').trim();
                            return RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(email)
                                ? null
                                : 'Escribe un Gmail válido.';
                          },
                        ),
                        const SizedBox(height: 8),
                        GoogleSignInButton(
                          onPressed: _registeredVerified || _isVerifyingGoogle
                              ? null
                              : _verifyRegisteredCustomer,
                          isLoading: _isVerifyingGoogle,
                          label: _registeredVerified
                              ? 'Cuenta verificada'
                              : 'Verificar con Google',
                        ),
                      ],
                      if (_mode == _OrderMode.delivery) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Dirección para el domicilio *',
                            prefixIcon: Icon(Icons.location_on_outlined),
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              _mode == _OrderMode.delivery &&
                                  (value == null || value.trim().isEmpty)
                              ? 'Escribe la dirección de entrega.'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.softOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_errorMessage!),
                ),
              ],
              if (_historySaveFailed) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _continueWithoutHistory,
                  child: const Text('Continuar sin guardar historial'),
                ),
              ],
              if (_message != null) ...[
                const SizedBox(height: 12),
                Container(
                  constraints: const BoxConstraints(maxHeight: 150),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.canvas,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(_message!),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _copyMessage,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar mensaje'),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _mode != null && !_isPreparing
                      ? _prepareOrder
                      : null,
                  icon: _isPreparing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.chat),
                  label: Text(
                    isNarrow
                        ? 'Preparar pedido'
                        : 'Preparar pedido en WhatsApp',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: TextStyle(
                      fontSize: isNarrow ? 13 : 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Los pedidos registrados se guardan como preparados, no confirmados. WhatsApp abrirá el mensaje para que confirmes el envío al restaurante.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppConstants.mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppConstants.softOrange : AppConstants.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppConstants.primary : AppConstants.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppConstants.primary),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppConstants.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
