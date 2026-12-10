import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../models/cart_item.dart';

class OrderService {
  String buildMessage({
    required String customerName,
    required String customerPhone,
    required String orderType,
    required String paymentMethod,
    required List<CartItem> items,
    required int total,
    String? deliveryAddress,
    String? tableNumber,
  }) {
    final lines = <String>[
      'Hola, quiero realizar este pedido:',
      '',
      'Cliente: $customerName',
      'WhatsApp: $customerPhone',
      'Modalidad: $orderType',
      if (tableNumber != null && tableNumber.trim().isNotEmpty)
        'Mesa: ${tableNumber.trim()}',
      if (deliveryAddress != null && deliveryAddress.trim().isNotEmpty)
        'Dirección: ${deliveryAddress.trim()}',
      'Método de pago: $paymentMethod',
      '',
      'Productos:',
      for (final item in items)
        '- ${item.product.name} x${item.quantity} | '
            '${_money(item.unitPrice)} c/u | Subtotal: ${_money(item.subtotal)}',
      '',
      'Total: ${_money(total)}',
      '',
      'Pedido preparado desde la página web de ${AppConstants.businessName}.',
    ];
    return lines.join('\n');
  }

  Uri buildWhatsAppUri(String businessPhone, String message) {
    final digits = businessPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      throw ArgumentError.value(
        businessPhone,
        'businessPhone',
        'Configura el número de WhatsApp del negocio.',
      );
    }
    return Uri.https('wa.me', '/$digits', {'text': message});
  }

  Future<bool> launchOrder(String businessPhone, String message) {
    final uri = buildWhatsAppUri(businessPhone, message);
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_self',
    );
  }

  String _money(int value) =>
      '${formatPrice(value)} ${AppConstants.currencyCode}';
}
