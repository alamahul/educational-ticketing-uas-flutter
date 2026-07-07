import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/pay_order_request.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';
import '../widgets/error_state.dart';
import '../widgets/order_card.dart' show OrderStatus;
import '../widgets/skeleton_loader.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final OrderService _orderService;
  late final PaymentService _paymentService;
  Order? _order;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _orderService = context.read<OrderService>();
    _paymentService = context.read<PaymentService>();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _orderService.getOrderDetail(widget.orderId);
      setState(() {
        _order = result.data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _cancel() async {
    try {
      await _orderService.cancelOrder(widget.orderId);
      _load();
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Error: $e');
    }
  }

  Future<void> _pay() async {
    final method = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text('Select Payment Method',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...['bank_transfer', 'e_wallet', 'virtual_account'].map((m) {
              final label = m.replaceAll('_', ' ').split(' ').map((w) =>
                  '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
              final icon = m == 'bank_transfer'
                  ? Icons.account_balance_rounded
                  : m == 'e_wallet'
                      ? Icons.account_balance_wallet_rounded
                      : Icons.credit_card_rounded;
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Theme.of(ctx).colorScheme.primary),
                ),
                title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () => Navigator.pop(ctx, m),
              );
            }),
          ],
        ),
      ),
    );
    if (method == null) return;
    try {
      await _paymentService.payOrder(
        widget.orderId,
        PayOrderRequest(paymentMethod: method),
      );
      _load();
      if (!mounted) return;
      _showSuccessSnackBar('Payment successful!');
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Error: $e');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white),
        const SizedBox(width: 8),
        Text(message),
      ]),
      backgroundColor: Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text('Order #${widget.orderId}')),
        body: _buildSkeleton(),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text('Order #${widget.orderId}')),
        body: ErrorState(message: _error!, onRetry: _load),
      );
    }

    final o = _order!;
    final status = OrderStatus.fromString(o.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Detail', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            _buildHeaderCard(o, status),
            const SizedBox(height: 16),
            // Order Info
            _buildInfoCard(o),
            const SizedBox(height: 16),
            // Items
            _buildItemsCard(o),
            const SizedBox(height: 16),
            // Payment Summary
            _buildSummaryCard(o),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(o, status),
    );
  }

  Widget _buildHeaderCard(Order o, OrderStatus status) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            status.chipColor.withOpacity(0.8),
            status.chipColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(o.orderCode,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                letterSpacing: 1,
              )),
          const SizedBox(height: 8),
          Row(children: [
            Icon(status.icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(status.label,
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Order o) {
    final theme = Theme.of(context);
    final dateFmt = DateFormat('d MMM yyyy, HH:mm');
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(context, 'Order Information', Icons.info_outline_rounded),
            const Divider(height: 20),
            _infoRow(context, 'Created', dateFmt.format(o.createdAt)),
            _infoRow(context, 'Expires', dateFmt.format(o.expiredAt)),
            if (o.paidAt != null)
              _infoRow(context, 'Paid At', dateFmt.format(o.paidAt!)),
            if (o.cancelledAt != null)
              _infoRow(context, 'Cancelled At', dateFmt.format(o.cancelledAt!)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard(Order o) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(context, 'Items', Icons.confirmation_number_rounded),
            const Divider(height: 20),
            ...o.items.map((item) => _OrderItemCard(item: item)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(Order o) {
    final fmt = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);
    final subtotal = o.items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final tax = o.totalAmount - subtotal;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(context, 'Payment Summary', Icons.payment_rounded),
            const Divider(height: 20),
            _SummaryRow(label: 'Subtotal', value: fmt.format(subtotal)),
            if (tax != 0)
              _SummaryRow(label: 'Tax & Fees', value: fmt.format(tax)),
            const Divider(height: 12),
            _SummaryRow(
              label: 'Total',
              value: fmt.format(o.totalAmount),
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(Order o, OrderStatus status) {
    if (o.status != 'pending') return const SizedBox.shrink();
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
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _cancel,
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _pay,
                icon: const Icon(Icons.payment_rounded),
                label: const Text('Pay Now',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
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

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonLoader.rounded(width: double.infinity, height: 100, radius: 20),
          const SizedBox(height: 16),
          SkeletonLoader.rounded(width: double.infinity, height: 120, radius: 16),
          const SizedBox(height: 16),
          SkeletonLoader.rounded(width: double.infinity, height: 150, radius: 16),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6))),
          Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final OrderItem item;
  const _OrderItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fmt = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.eventTitle,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${item.ticketTypeName} × ${item.quantity}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6))),
              Text(fmt.format(item.subtotal),
                  style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
            ],
          ),
          Text(fmt.format(item.pricePerTicket) + ' each',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 11)),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7)),
          ),
          Text(
            value,
            style: isTotal
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary)
                : theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
