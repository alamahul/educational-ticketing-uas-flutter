class OrderItem {
  final int id;
  final int ticketTypeId;
  final String ticketTypeName;
  final String eventTitle;
  final int quantity;
  final double pricePerTicket;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.ticketTypeId,
    required this.ticketTypeName,
    required this.eventTitle,
    required this.quantity,
    required this.pricePerTicket,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as int,
      ticketTypeId: json['ticket_type_id'] as int,
      ticketTypeName: json['ticket_type_name'] as String,
      eventTitle: json['event_title'] as String,
      quantity: json['quantity'] as int,
      pricePerTicket: (json['price_per_ticket'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
    );
  }
}
