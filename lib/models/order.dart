import 'order_item.dart';

class Order {
  final int id;
  final String orderCode;
  final String status;
  final double totalAmount;
  final DateTime expiredAt;
  final DateTime? paidAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.totalAmount,
    required this.expiredAt,
    this.paidAt,
    this.cancelledAt,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      orderCode: json['order_code'] as String,
      status: json['status'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      expiredAt: DateTime.parse(json['expired_at'] as String),
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: (json['items'] as List)
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OrderEnvelope {
  final Order data;
  final String message;

  OrderEnvelope({required this.data, required this.message});

  factory OrderEnvelope.fromJson(Map<String, dynamic> json) {
    return OrderEnvelope(
      data: Order.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}

class OrderListEnvelope {
  final List<Order> data;
  final dynamic meta;
  final String message;

  OrderListEnvelope({required this.data, this.meta, required this.message});

  factory OrderListEnvelope.fromJson(Map<String, dynamic> json) {
    return OrderListEnvelope(
      data: (json['data'] as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: json['meta'],
      message: json['message'] as String,
    );
  }
}
