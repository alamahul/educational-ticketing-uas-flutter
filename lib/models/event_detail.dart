import 'category_ref.dart';
import 'venue_detail.dart';
import 'ticket_type_detail.dart';

class EventDetail {
  final int id;
  final String title;
  final String slug;
  final String description;
  final String? posterUrl;
  final CategoryRef category;
  final VenueDetail venue;
  final DateTime eventAt;
  final DateTime salesStartAt;
  final DateTime salesEndAt;
  final String status;
  final List<TicketTypeDetail> ticketTypes;

  EventDetail({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    this.posterUrl,
    required this.category,
    required this.venue,
    required this.eventAt,
    required this.salesStartAt,
    required this.salesEndAt,
    required this.status,
    required this.ticketTypes,
  });

  factory EventDetail.fromJson(Map<String, dynamic> json) {
    return EventDetail(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String,
      posterUrl: json['poster_url'] as String?,
      category: CategoryRef.fromJson(json['category'] as Map<String, dynamic>),
      venue: VenueDetail.fromJson(json['venue'] as Map<String, dynamic>),
      eventAt: DateTime.parse(json['event_at'] as String),
      salesStartAt: DateTime.parse(json['sales_start_at'] as String),
      salesEndAt: DateTime.parse(json['sales_end_at'] as String),
      status: json['status'] as String,
      ticketTypes: (json['ticket_types'] as List)
          .map((e) => TicketTypeDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EventDetailEnvelope {
  final EventDetail data;
  final String message;

  EventDetailEnvelope({required this.data, required this.message});

  factory EventDetailEnvelope.fromJson(Map<String, dynamic> json) {
    return EventDetailEnvelope(
      data: EventDetail.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}
