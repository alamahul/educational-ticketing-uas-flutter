class TicketTypeDetail {
  final int id;
  final String name;
  final double price;
  final int quota;
  final int soldQuantity;
  final int remainingQuantity;

  TicketTypeDetail({
    required this.id,
    required this.name,
    required this.price,
    required this.quota,
    required this.soldQuantity,
    required this.remainingQuantity,
  });

  factory TicketTypeDetail.fromJson(Map<String, dynamic> json) {
    return TicketTypeDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quota: json['quota'] as int,
      soldQuantity: json['sold_quantity'] as int,
      remainingQuantity: json['remaining_quantity'] as int,
    );
  }
}
