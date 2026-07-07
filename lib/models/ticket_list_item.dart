class TicketEventSummary {
  final int id;
  final String title;
  final String venueName;
  final String city;
  final DateTime eventAt;

  TicketEventSummary({
    required this.id,
    required this.title,
    required this.venueName,
    required this.city,
    required this.eventAt,
  });

  factory TicketEventSummary.fromJson(Map<String, dynamic> json) {
    return TicketEventSummary(
      id: json['id'] as int,
      title: json['title'] as String,
      venueName: json['venue_name'] as String,
      city: json['city'] as String,
      eventAt: DateTime.parse(json['event_at'] as String),
    );
  }
}

class TicketListItem {
  final int id;
  final String ticketCode;
  final String status;
  final TicketEventSummary event;

  TicketListItem({
    required this.id,
    required this.ticketCode,
    required this.status,
    required this.event,
  });

  factory TicketListItem.fromJson(Map<String, dynamic> json) {
    return TicketListItem(
      id: json['id'] as int,
      ticketCode: json['ticket_code'] as String,
      status: json['status'] as String,
      event: TicketEventSummary.fromJson(json['event'] as Map<String, dynamic>),
    );
  }
}

class TicketListEnvelope {
  final List<TicketListItem> data;
  final String message;

  TicketListEnvelope({required this.data, required this.message});

  factory TicketListEnvelope.fromJson(Map<String, dynamic> json) {
    return TicketListEnvelope(
      data: (json['data'] as List)
          .map((e) => TicketListItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String,
    );
  }
}
