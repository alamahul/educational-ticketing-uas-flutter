import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/event_detail.dart';
import '../models/create_order_request.dart';
import '../services/catalogue_service.dart';
import '../services/order_service.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/error_state.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late final CatalogueService _catalogueService;
  late final OrderService _orderService;
  EventDetail? _event;
  bool _loading = true;
  String? _error;
  final _qtyCtrl = TextEditingController(text: '1');
  int? _selectedTicketTypeId;

  // List gambar placeholder acak dari Unsplash
  final List<String> randomEventImg = [
    'https://images.unsplash.com/photo-1646579886135-068c73800308?q=80&w=1031&auto=format&fit=crop&ixlib=rb-4.1.0',
    'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0',
    'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?q=80&w=812&auto=format&fit=crop&ixlib=rb-4.1.0',
  ];

  // Mengambil gambar fallback berdasarkan eventId agar tidak berubah saat setState
  String get _fallbackImageUrl {
    return randomEventImg[widget.eventId % randomEventImg.length];
  }

  @override
  void initState() {
    super.initState();
    _catalogueService = context.read<CatalogueService>();
    _orderService = context.read<OrderService>();
    _load();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _catalogueService.getEventDetail(widget.eventId);
      setState(() {
        _event = result.data;
        _loading = false;
        if (result.data.ticketTypes.isNotEmpty) {
          _selectedTicketTypeId = result.data.ticketTypes.first.id;
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _order(int ticketTypeId) async {
    final qty = int.tryParse(_qtyCtrl.text) ?? 1;
    try {
      await _orderService.createOrder(
        CreateOrderRequest(ticketTypeId: ticketTypeId, quantity: qty),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Order created successfully!'),
          ]),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Detail')),
        body: _buildSkeletonDetail(),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Detail')),
        body: ErrorState(message: _error!, onRetry: _load),
      );
    }

    final e = _event!;
    final selectedTicketType = e.ticketTypes.isEmpty
        ? null
        : e.ticketTypes.firstWhere(
            (tt) => tt.id == _selectedTicketTypeId,
            orElse: () => e.ticketTypes.first,
          );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              stretch: true,
              leadingWidth: 68,
              leading: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Container(
                      height: 40,
                      width: 40,
                      color: Colors.black.withOpacity(0.4), 
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.arrow_back_rounded, 
                          color: Colors.white,
                          size: 22,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
              ),
              // ----------------------------------
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  e.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    e.posterUrl != null && e.posterUrl!.isNotEmpty
                        ? Image.network(
                            e.posterUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _posterPlaceholder(),
                          )
                        : _posterPlaceholder(),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                          stops: [0.4, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(e),
                _buildVenueSection(e),
                _buildDescriptionSection(e),
                _buildTicketTypesSection(e),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: selectedTicketType != null
          ? _buildStickyBottomBar(selectedTicketType)
          : null,
    );
  }

  // Widget placeholder yang sekarang memuat gambar Unsplash acak
  Widget _posterPlaceholder() {
    return Image.network(
      _fallbackImageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Fallback terakhir jika internet terputus / Unsplash gagal diakses
        return Container(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Center(
            child: Icon(
              Icons.event_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(EventDetail e) {
    final theme = Theme.of(context);
    final fmt = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);
    final minPrice = e.ticketTypes.isEmpty
        ? null
        : e.ticketTypes.map((t) => t.price).reduce((a, b) => a < b ? a : b);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _chip(e.category.name, theme.colorScheme.primaryContainer,
                  theme.colorScheme.onPrimaryContainer),
              const SizedBox(width: 8),
              _chip(e.status.toUpperCase(),
                  e.status == 'published' ? Colors.green.shade100 : Colors.orange.shade100,
                  e.status == 'published' ? Colors.green.shade800 : Colors.orange.shade800),
            ],
          ),
          const SizedBox(height: 16),
          _infoRow(Icons.calendar_today_rounded,
              DateFormat('EEEE, d MMMM yyyy').format(e.eventAt)),
          const SizedBox(height: 8),
          _infoRow(Icons.access_time_rounded, DateFormat('HH:mm').format(e.eventAt)),
          const SizedBox(height: 8),
          if (minPrice != null)
            _infoRow(Icons.sell_rounded,
                minPrice == 0 ? 'Free' : 'From ${fmt.format(minPrice)}'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }

  Widget _chip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }

  Widget _buildVenueSection(EventDetail e) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Text('Venue', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          Text(e.venue.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(e.venue.address, style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 2),
          Text(e.venue.city, style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6))),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(EventDetail e) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About this event',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(e.description, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildTicketTypesSection(EventDetail e) {
    final theme = Theme.of(context);
    final fmt = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ticket Types',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...e.ticketTypes.map((tt) {
            final isSelected = _selectedTicketTypeId == tt.id;
            return GestureDetector(
              onTap: tt.remainingQuantity > 0
                  ? () => setState(() => _selectedTicketTypeId = tt.id)
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primaryContainer.withOpacity(0.4)
                      : theme.colorScheme.surface,
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withOpacity(0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tt.name,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            fmt.format(tt.price),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.primary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${tt.remainingQuantity} / ${tt.quota} remaining',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.5)),
                          ),
                        ],
                      ),
                    ),
                    if (tt.remainingQuantity <= 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text('SOLD OUT',
                            style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      )
                    else if (isSelected)
                      Icon(Icons.check_circle_rounded,
                          color: theme.colorScheme.primary, size: 24),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar(dynamic selectedTicketType) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outline.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_rounded),
                    onPressed: () {
                      final qty = int.tryParse(_qtyCtrl.text) ?? 1;
                      if (qty > 1) _qtyCtrl.text = (qty - 1).toString();
                    },
                    iconSize: 18,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                  SizedBox(
                    width: 36,
                    child: TextField(
                      controller: _qtyCtrl,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () {
                      final qty = int.tryParse(_qtyCtrl.text) ?? 1;
                      if (qty < selectedTicketType.remainingQuantity) {
                        _qtyCtrl.text = (qty + 1).toString();
                      }
                    },
                    iconSize: 18,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: selectedTicketType.remainingQuantity > 0
                    ? () => _order(selectedTicketType.id)
                    : null,
                icon: const Icon(Icons.shopping_cart_rounded),
                label: const Text('Buy Ticket',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonDetail() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader.rounded(width: double.infinity, height: 220, radius: 16),
          const SizedBox(height: 16),
          SkeletonLoader.rounded(width: 200, height: 20, radius: 4),
          const SizedBox(height: 10),
          SkeletonLoader.rounded(width: 150, height: 16, radius: 4),
          const SizedBox(height: 6),
          SkeletonLoader.rounded(width: 120, height: 16, radius: 4),
        ],
      ),
    );
  }
}