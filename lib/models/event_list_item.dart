import 'category_ref.dart';
import 'venue_list_ref.dart';

class EventListItem {
  final int id;
  final String title;
  final String slug;
  final String? posterUrl;
  final CategoryRef category;
  final VenueListRef venue;
  final DateTime eventAt;
  final double? minPrice;
  final bool isAvailable;

  EventListItem({
    required this.id,
    required this.title,
    required this.slug,
    this.posterUrl,
    required this.category,
    required this.venue,
    required this.eventAt,
    this.minPrice,
    required this.isAvailable,
  });

  factory EventListItem.fromJson(Map<String, dynamic> json) {
    return EventListItem(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      posterUrl: json['poster_url'] as String?,
      category: CategoryRef.fromJson(json['category'] as Map<String, dynamic>),
      venue: VenueListRef.fromJson(json['venue'] as Map<String, dynamic>),
      eventAt: DateTime.parse(json['event_at'] as String),
      minPrice: (json['min_price'] as num?)?.toDouble(),
      isAvailable: json['is_available'] as bool,
    );
  }
}

class EventListEnvelope {
  final List<EventListItem> data;
  final dynamic meta;
  final String message;

  EventListEnvelope({required this.data, this.meta, required this.message});

  factory EventListEnvelope.fromJson(Map<String, dynamic> json) {
    return EventListEnvelope(
      data: (json['data'] as List)
          .map((e) => EventListItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: json['meta'],
      message: json['message'] as String,
    );
  }
}
