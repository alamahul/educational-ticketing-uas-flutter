import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket_list_item.dart';

/// Ticket status enum for unified color/icon/label mapping.
enum TicketStatus {
  active,
  used,
  cancelled,
  unknown;

  static TicketStatus fromString(String status) {
    switch (status) {
      case 'active':
        return TicketStatus.active;
      case 'used':
        return TicketStatus.used;
      case 'cancelled':
        return TicketStatus.cancelled;
      default:
        return TicketStatus.unknown;
    }
  }

  Color get color {
    switch (this) {
      case TicketStatus.active:
        return const Color(0xFF1B5E20);
      case TicketStatus.used:
        return const Color(0xFF0D47A1);
      case TicketStatus.cancelled:
        return const Color(0xFFB71C1C);
      case TicketStatus.unknown:
        return const Color(0xFF616161);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case TicketStatus.active:
        return const Color(0xFFE8F5E9);
      case TicketStatus.used:
        return const Color(0xFFE3F2FD);
      case TicketStatus.cancelled:
        return const Color(0xFFFFEBEE);
      case TicketStatus.unknown:
        return const Color(0xFFF5F5F5);
    }
  }

  IconData get icon {
    switch (this) {
      case TicketStatus.active:
        return Icons.confirmation_number_rounded;
      case TicketStatus.used:
        return Icons.done_all_rounded;
      case TicketStatus.cancelled:
        return Icons.cancel_rounded;
      case TicketStatus.unknown:
        return Icons.help_outline_rounded;
    }
  }

  String get label {
    switch (this) {
      case TicketStatus.active:
        return 'ACTIVE';
      case TicketStatus.used:
        return 'USED';
      case TicketStatus.cancelled:
        return 'CANCELLED';
      case TicketStatus.unknown:
        return 'UNKNOWN';
    }
  }
}

/// Custom ticket-style card for displaying a ticket in a list.
class TicketCard extends StatelessWidget {
  final TicketListItem ticket;
  final VoidCallback? onTap;

  const TicketCard({
    super.key,
    required this.ticket,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = TicketStatus.fromString(ticket.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Colored left stripe
                Container(
                  width: 6,
                  color: status.color,
                ),
                // Main content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        // Icon background
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: status.backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            status.icon,
                            color: status.color,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Info column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                ticket.ticketCode,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ticket.event.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 12,
                                      color: theme.colorScheme.onSurface.withOpacity(0.5)),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      '${ticket.event.venueName}, ${ticket.event.city}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded,
                                      size: 12,
                                      color: theme.colorScheme.onSurface.withOpacity(0.5)),
                                  const SizedBox(width: 2),
                                  Text(
                                    DateFormat('d MMM yyyy, HH:mm').format(ticket.event.eventAt),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Status chip
                        _buildStatusChip(status),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(TicketStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: status.color.withOpacity(0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}
