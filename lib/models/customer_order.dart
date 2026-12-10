import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerOrderLine {
  const CustomerOrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  final String productId;
  final String name;
  final int quantity;
  final int unitPrice;
  final int subtotal;

  factory CustomerOrderLine.fromMap(Map<String, dynamic> data) {
    return CustomerOrderLine(
      productId: data['productId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (data['unitPrice'] as num?)?.toInt() ?? 0,
      subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
    );
  }
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.customerUid,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.orderType,
    required this.paymentMethod,
    required this.items,
    required this.total,
    required this.status,
    this.deliveryAddress,
    this.tableNumber,
    this.createdAt,
  });

  final String id;
  final String customerUid;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String orderType;
  final String paymentMethod;
  final List<CustomerOrderLine> items;
  final int total;
  final String status;
  final String? deliveryAddress;
  final String? tableNumber;
  final DateTime? createdAt;

  factory CustomerOrder.fromMap(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return CustomerOrder(
      id: id,
      customerUid: data['customerUid'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      customerEmail: data['customerEmail'] as String? ?? '',
      customerPhone: data['customerPhone'] as String? ?? '',
      orderType: data['orderType'] as String? ?? '',
      paymentMethod: data['paymentMethod'] as String? ?? '',
      items: [
        for (final item in data['items'] as List? ?? const [])
          if (item is Map<String, dynamic>) CustomerOrderLine.fromMap(item),
      ],
      total: (data['total'] as num?)?.toInt() ?? 0,
      status: data['status'] as String? ?? '',
      deliveryAddress: data['deliveryAddress'] as String?,
      tableNumber: data['tableNumber'] as String?,
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : createdAt is DateTime
          ? createdAt
          : null,
    );
  }
}
