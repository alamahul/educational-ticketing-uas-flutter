import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket_list_item.dart';
import '../services/ticket_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/ticket_card.dart';
import 'ticket_detail_screen.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key, this.ticketService});
  final TicketService? ticketService;

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen>
    with SingleTickerProviderStateMixin {
  late final TicketService _service;
  List<TicketListItem> _tickets = [];
  bool _loading = true;
  String? _error;
  late TabController _tabController;

  static const _tabs = ['All', 'Active', 'Used', 'Cancelled'];
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.ticketService ?? context.read<TicketService>();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.getTickets();
      setState(() {
        _tickets = result.data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<TicketListItem> get _filteredTickets {
    if (_selectedTab == 0) return _tickets;
    final statusFilter = _tabs[_selectedTab].toLowerCase();
    return _tickets.where((t) => t.status == statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tickets', style: TextStyle(fontWeight: FontWeight.bold)),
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
      return ErrorState(message: _error!, onRetry: _load);
    }

    final filtered = _filteredTickets;
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.confirmation_number_rounded,
        title: 'No tickets found',
        description: _selectedTab == 0
            ? "You don't have any tickets yet. Buy a ticket to get started!"
            : 'No ${_tabs[_selectedTab].toLowerCase()} tickets found.',
        actionLabel: 'Refresh',
        onAction: _load,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: filtered.length,
        itemBuilder: (_, i) {
          final t = filtered[i];
          return TicketCard(
            ticket: t,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TicketDetailScreen(ticketId: t.id)),
            ),
          );
        },
      ),
    );
  }
}
