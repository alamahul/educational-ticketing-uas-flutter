class PayOrderResult {
  final int orderId;
  final String orderCode;
  final String paymentStatus;
  final String orderStatus;
  final String paymentMethod;
  final String paymentCode;
  final double amount;
  final DateTime paidAt;
  final int generatedTicketCount;

  PayOrderResult({
    required this.orderId,
    required this.orderCode,
    required this.paymentStatus,
    required this.orderStatus,
    required this.paymentMethod,
    required this.paymentCode,
    required this.amount,
    required this.paidAt,
    required this.generatedTicketCount,
  });

  factory PayOrderResult.fromJson(Map<String, dynamic> json) {
    return PayOrderResult(
      orderId: json['order_id'] as int,
      orderCode: json['order_code'] as String,
      paymentStatus: json['payment_status'] as String,
      orderStatus: json['order_status'] as String,
      paymentMethod: json['payment_method'] as String,
      paymentCode: json['payment_code'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAt: DateTime.parse(json['paid_at'] as String),
      generatedTicketCount: json['generated_ticket_count'] as int,
    );
  }
}

class PayOrderEnvelope {
  final PayOrderResult data;
  final String message;

  PayOrderEnvelope({required this.data, required this.message});

  factory PayOrderEnvelope.fromJson(Map<String, dynamic> json) {
    return PayOrderEnvelope(
      data: PayOrderResult.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}
