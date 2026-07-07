class CreateOrderRequest {
  final int ticketTypeId;
  final int quantity;

  CreateOrderRequest({required this.ticketTypeId, required this.quantity});

  Map<String, dynamic> toJson() => {
        'ticket_type_id': ticketTypeId,
        'quantity': quantity,
      };
}
