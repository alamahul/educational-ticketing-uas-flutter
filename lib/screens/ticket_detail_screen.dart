import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/ticket_detail.dart';
import '../services/ticket_service.dart';
import '../widgets/error_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/ticket_card.dart' show TicketStatus;

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late final TicketService _service;
  TicketDetail? _ticket;
  bool _loading = true;
  String? _error;
  bool _termsExpanded = false;

  @override
  void initState() {
    super.initState();
    _service = context.read<TicketService>();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.getTicketDetail(widget.ticketId);
      setState(() {
        _ticket = result.data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket')),
        body: _buildSkeleton(),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket')),
        body: ErrorState(message: _error!, onRetry: _load),
      );
    }

    final t = _ticket!;
    final status = TicketStatus.fromString(t.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ticket', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _shareTicket(t),
            tooltip: 'Share Ticket',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          children: [
            _buildTicketCard(t, status),
            const SizedBox(height: 20),
            _buildTermsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketCard(TicketDetail t, TicketStatus status) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section: Status banner + event info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  status.color.withOpacity(0.7),
                  status.color,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.event.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white38),
                      ),
                      child: Text(
                        status.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ticketInfoRow(
                    Icons.location_on_rounded,
                    '${t.event.venueName}, ${t.event.city}',
                    Colors.white70),
                const SizedBox(height: 6),
                _ticketInfoRow(
                    Icons.calendar_today_rounded,
                    DateFormat('EEEE, d MMMM yyyy').format(t.event.eventAt),
                    Colors.white70),
                const SizedBox(height: 6),
                _ticketInfoRow(
                    Icons.access_time_rounded,
                    DateFormat('HH:mm').format(t.event.eventAt),
                    Colors.white70),
              ],
            ),
          ),
          // Perforation divider
          _buildPerforation(),
          // Bottom section: QR Code + Ticket details
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // QR Code
                _TicketQRCode(qrValue: t.qrCodeValue, status: status),
                const SizedBox(height: 20),
                // Ticket info rows
                _TicketInfoRow(label: 'Ticket Code', value: t.ticketCode),
                const Divider(height: 20),
                _TicketInfoRow(label: 'Ticket Type', value: t.ticketType.name),
                const Divider(height: 20),
                _TicketInfoRow(
                  label: 'Price',
                  value: NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0)
                      .format(t.ticketType.price),
                ),
                const Divider(height: 20),
                _TicketInfoRow(label: 'Holder Name', value: t.holder.name),
                const Divider(height: 20),
                _TicketInfoRow(label: 'Holder Email', value: t.holder.email),
                const Divider(height: 20),
                _TicketInfoRow(label: 'Venue Address', value: t.event.venueAddress),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerforation() {
    return Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.transparent,
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, constraints) {
              final dashCount = (constraints.maxWidth / 10).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  dashCount,
                  (_) => Container(
                    width: 6,
                    height: 2,
                    color: Colors.grey.shade300,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 20),
      ],
    );
  }

  Widget _ticketInfoRow(IconData icon, String text, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsSection() {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        onExpansionChanged: (val) => setState(() => _termsExpanded = val),
        initiallyExpanded: _termsExpanded,
        leading: Icon(Icons.gavel_rounded, color: theme.colorScheme.primary),
        title: const Text('Terms & Conditions',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              '1. This ticket is valid only for the event stated above.\n'
              '2. Ticket is non-transferable and non-refundable.\n'
              '3. Present this QR code at the entrance for scanning.\n'
              '4. Management reserves the right to refuse admission.\n'
              '5. Keep this ticket safe — it cannot be replaced if lost.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonLoader.rounded(width: double.infinity, height: 300, radius: 24),
          const SizedBox(height: 20),
          SkeletonLoader.rounded(width: double.infinity, height: 60, radius: 16),
        ],
      ),
    );
  }

  void _shareTicket(TicketDetail t) {
    Clipboard.setData(ClipboardData(text: t.qrCodeValue));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(children: [
          Icon(Icons.copy, color: Colors.white),
          SizedBox(width: 8),
          Text('Ticket code copied to clipboard!'),
        ]),
        backgroundColor: Colors.indigo.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// QR Code placeholder with decorative dots pattern.
class _TicketQRCode extends StatelessWidget {
  final String qrValue;
  final TicketStatus status;

  const _TicketQRCode({required this.qrValue, required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 200,
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: status.color.withOpacity(0.3),
              width: 3,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: status.color.withOpacity(0.1),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CustomPaint(
            size: const Size(168, 168),
            painter: _QrPatternPainter(color: status.color),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: qrValue));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('QR code value copied!'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.copy_rounded, size: 14, color: theme.colorScheme.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  qrValue,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Decorative QR pattern painter.
class _QrPatternPainter extends CustomPainter {
  final Color color;
  _QrPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final s = size.width / 10;

    // Corner squares
    _drawCorner(canvas, paint, 0, 0, s);
    _drawCorner(canvas, paint, size.width - 4 * s, 0, s);
    _drawCorner(canvas, paint, 0, size.height - 4 * s, s);

    // Small dots
    final smallPaint = Paint()..color = color.withOpacity(0.5);
    for (int row = 5; row < 10; row++) {
      for (int col = 5; col < 10; col++) {
        if ((row + col) % 2 == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(col * s, row * s, s * 0.8, s * 0.8),
              Radius.circular(s * 0.2),
            ),
            smallPaint,
          );
        }
      }
    }

    for (int row = 0; row < 4; row++) {
      for (int col = 5; col < 10; col++) {
        if ((row + col) % 2 == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(col * s, row * s, s * 0.8, s * 0.8),
              Radius.circular(s * 0.2),
            ),
            smallPaint,
          );
        }
      }
    }

    for (int row = 5; row < 10; row++) {
      for (int col = 0; col < 4; col++) {
        if ((row + col) % 2 == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(col * s, row * s, s * 0.8, s * 0.8),
              Radius.circular(s * 0.2),
            ),
            smallPaint,
          );
        }
      }
    }
  }

  void _drawCorner(Canvas canvas, Paint paint, double x, double y, double s) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 4 * s, 4 * s),
        Radius.circular(s * 0.4),
      ),
      paint,
    );
    final inner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + s * 0.7, y + s * 0.7, 2.6 * s, 2.6 * s),
        Radius.circular(s * 0.2),
      ),
      inner,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + s * 1.2, y + s * 1.2, 1.6 * s, 1.6 * s),
        Radius.circular(s * 0.1),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Reusable row for displaying ticket info label and value.
class _TicketInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _TicketInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
