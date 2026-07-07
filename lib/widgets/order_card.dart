import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';

/// Order status enum for unified color/icon/label mapping.
enum OrderStatus {
  paid,
  pending,
  cancelled,
  expired,
  unknown;

  static OrderStatus fromString(String status) {
    switch (status) {
      case 'paid':
        return OrderStatus.paid;
      case 'pending':
        return OrderStatus.pending;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'expired':
        return OrderStatus.expired;
      default:
        return OrderStatus.unknown;
    }
  }

  Color get chipColor {
    switch (this) {
      case OrderStatus.paid:
        return const Color(0xFF2E7D32); // dark green
      case OrderStatus.pending:
        return const Color(0xFFE65100); // deep orange
      case OrderStatus.cancelled:
        return const Color(0xFFC62828); // dark red
      case OrderStatus.expired:
        return const Color(0xFF757575); // grey
      case OrderStatus.unknown:
        return const Color(0xFF757575);
    }
  }

  Color get chipBackground {
    switch (this) {
      case OrderStatus.paid:
        return const Color(0xFFE8F5E9);
      case OrderStatus.pending:
        return const Color(0xFFFFF3E0);
      case OrderStatus.cancelled:
        return const Color(0xFFFFEBEE);
      case OrderStatus.expired:
        return const Color(0xFFF5F5F5);
      case OrderStatus.unknown:
        return const Color(0xFFF5F5F5);
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.paid:
        return Icons.check_circle_rounded;
      case OrderStatus.pending:
        return Icons.access_time_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_rounded;
      case OrderStatus.expired:
        return Icons.timer_off_rounded;
      case OrderStatus.unknown:
        return Icons.help_outline_rounded;
    }
  }

  String get label {
    switch (this) {
      case OrderStatus.paid:
        return 'PAID';
      case OrderStatus.pending:
        return 'PENDING';
      case OrderStatus.cancelled:
        return 'CANCELLED';
      case OrderStatus.expired:
        return 'EXPIRED';
      case OrderStatus.unknown:
        return 'UNKNOWN';
    }
  }
}

/// Custom card widget for displaying an order in a list.
class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = OrderStatus.fromString(order.status);
    final fmt = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order code + Status chip
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.orderCode,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(status),
                ],
              ),
              const Divider(height: 20),
              // Item preview
              if (order.items.isNotEmpty) ...[
                Text(
                  order.items.map((i) => i.eventTitle).toSet().join(', '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
              ],
              // Footer: Date + Amount
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 13, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('d MMM yyyy').format(order.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    fmt.format(order.totalAmount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status.chipBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 12, color: status.chipColor),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: status.chipColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
