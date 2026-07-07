import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/order_card.dart';
import '../widgets/skeleton_loader.dart';
import 'order_detail_screen.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key, this.orderService});
  final OrderService? orderService;

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen>
    with SingleTickerProviderStateMixin {
  late final OrderService _service;
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;
  late TabController _tabController;

  static const _tabs = ['All', 'Paid', 'Pending', 'Cancelled', 'Expired'];
  int _selectedTab = 0;

  // Pagination
  int _page = 1;
  static const int _perPage = 20;
  bool _hasMore = true;
  bool _loadingMore = false;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _service = widget.orderService ?? context.read<OrderService>();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
        _load(reset: true);
      }
    });
    _scrollCtrl.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      if (_hasMore && !_loadingMore) _loadMore();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
    }
    setState(() {
      _loading = reset;
      _error = null;
    });
    try {
      final result = await _service.getOrders(page: _page, perPage: _perPage);
      setState(() {
        if (reset) {
          _orders = result.data;
        } else {
          _orders = [..._orders, ...result.data];
        }
        _hasMore = result.data.length >= _perPage;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore) return;
    setState(() => _loadingMore = true);
    _page++;
    await _load();
  }

  List<Order> get _filteredOrders {
    if (_selectedTab == 0) return _orders;
    final statusFilter = _tabs[_selectedTab].toLowerCase();
    return _orders.where((o) => o.status == statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          indicatorWeight: 3,
          padding: EdgeInsets.zero,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SkeletonList(itemCount: 6),
        ),
      );
    }
    if (_error != null) {
      return ErrorState(message: _error!, onRetry: () => _load(reset: true));
    }

    final filtered = _filteredOrders;
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: "You haven't placed any orders yet",
        description: "Orders you place will appear here.",
        actionLabel: 'Refresh',
        onAction: () => _load(reset: true),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView.builder(
        controller: _scrollCtrl,
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: filtered.length + (_loadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == filtered.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final o = filtered[i];
          return OrderCard(
            order: o,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
            ),
          );
        },
      ),
    );
  }
}
