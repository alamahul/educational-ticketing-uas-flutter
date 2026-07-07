class PayOrderRequest {
  final String paymentMethod;

  PayOrderRequest({required this.paymentMethod});

  Map<String, dynamic> toJson() => {'payment_method': paymentMethod};
}
