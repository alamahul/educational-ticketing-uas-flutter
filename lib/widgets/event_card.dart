import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event_list_item.dart';

/// Custom card widget for displaying an event in a list.
class EventCard extends StatelessWidget {
  final EventListItem event;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priceStr = _formatPrice(event.minPrice);
    final isFree = event.minPrice == null || event.minPrice == 0;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image
            _buildBanner(context),
            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip + Availability badge
                  Row(
                    children: [
                      _CategoryChip(name: event.category.name),
                      const Spacer(),
                      if (!event.isAvailable)
                        _StatusBadge(label: 'SOLD OUT', color: Colors.red.shade400),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Title
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Venue & Date row
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded,
                          size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${event.venue.name}, ${event.venue.city}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded,
                          size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('EEE, d MMM yyyy').format(event.eventAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Price
                  Row(
                    children: [
                      if (isFree)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.shade400, width: 1),
                          ),
                          child: Text(
                            'FREE',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Starts from',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.5),
                              ),
                            ),
                            Text(
                              priceStr,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      const Spacer(),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: theme.colorScheme.primary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner(BuildContext context) {
    // List gambar placeholder dari Unsplash
    final List<String> randomEventImg = [
      'https://images.unsplash.com/photo-1646579886135-068c73800308?q=80&w=1031&auto=format&fit=crop&ixlib=rb-4.1.0',
      'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0',
      'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?q=80&w=812&auto=format&fit=crop&ixlib=rb-4.1.0',
    ];
    final int imageIndex = event.title.hashCode.abs() % randomEventImg.length;
    final String fallbackUrl = randomEventImg[imageIndex];

    if (event.posterUrl != null && event.posterUrl!.isNotEmpty) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(
          event.posterUrl!,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _BannerPlaceholder(imageUrl: fallbackUrl);
          },
          errorBuilder: (_, __, ___) => _BannerPlaceholder(imageUrl: fallbackUrl),
        ),
      );
    }
    return _BannerPlaceholder(imageUrl: fallbackUrl);
  }

  String _formatPrice(double? price) {
    if (price == null || price == 0) return 'Free';
    return NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0).format(price);
  }
}

class _BannerPlaceholder extends StatelessWidget {
  final String imageUrl;

  const _BannerPlaceholder({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          final theme = Theme.of(context);
          return Container(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            child: Center(
              child: Icon(
                Icons.event_rounded,
                size: 48,
                color: theme.colorScheme.primary.withOpacity(0.4),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String name;
  const _CategoryChip({required this.name});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: theme.colorScheme.onPrimaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}