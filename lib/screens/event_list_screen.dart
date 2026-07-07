import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_detail.dart';
import '../models/event_list_item.dart';
import '../services/catalogue_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/event_card.dart';
import '../widgets/skeleton_loader.dart';
import 'event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key, this.catalogueService});
  final CatalogueService? catalogueService;

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  late final CatalogueService _service;
  List<EventListItem> _events = [];
  List<EventListItem> _cachedEvents = [];
  List<CategoryDetail> _categories = [];
  bool _loading = true;
  String? _error;
  final _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  int? _selectedCategoryId;

  // Pagination
  int _page = 1;
  static const int _perPage = 10;
  bool _hasMore = true;
  bool _loadingMore = false;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _service = widget.catalogueService ?? context.read<CatalogueService>();
    _searchCtrl.addListener(_onSearchChanged);
    _scrollCtrl.addListener(_onScroll);
    _loadCategories();
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _load(reset: true);
    });
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      if (_hasMore && !_loadingMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadCategories() async {
    try {
      final result = await _service.getCategories();
      if (mounted) {
        setState(() => _categories = result.data);
      }
    } catch (_) {
      // fail silently for categories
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
      final search = _searchCtrl.text.trim();
      // Use in-memory cache if same search & no category filter
      if (reset && search.isEmpty && _selectedCategoryId == null && _cachedEvents.isNotEmpty) {
        setState(() {
          _events = _cachedEvents;
          _loading = false;
        });
        return;
      }

      final result = await _service.getEvents(
        search: search.isNotEmpty ? search : null,
        categoryId: _selectedCategoryId,
        page: _page,
        perPage: _perPage,
      );

      setState(() {
        if (reset) {
          _events = result.data;
        } else {
          _events = [..._events, ...result.data];
        }
        _hasMore = result.data.length >= _perPage;
        _loading = false;
        _loadingMore = false;
      });

      // Cache results when no filters
      if (search.isEmpty && _selectedCategoryId == null) {
        _cachedEvents = List.from(_events);
      }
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

  void _selectCategory(int? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search events...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        _load(reset: true);
                      },
                    )
                  : null,
              filled: true,
              fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        // Category Filter Chips
        if (_categories.isNotEmpty)
          _buildCategoryChips(),
        const SizedBox(height: 4),
        // Body
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildChip(null, 'All'),
          ..._categories.map((c) => _buildChip(c.id, c.name)),
        ],
      ),
    );
  }

  Widget _buildChip(int? categoryId, String label) {
    final isSelected = _selectedCategoryId == categoryId;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => _selectCategory(categoryId),
        selectedColor: theme.colorScheme.primaryContainer,
        checkmarkColor: theme.colorScheme.primary,
        labelStyle: TextStyle(
          color: isSelected
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurface.withOpacity(0.7),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        side: isSelected
            ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
            : BorderSide(color: theme.colorScheme.outline.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SkeletonList(itemCount: 5),
        ),
      );
    }
    if (_error != null) {
      return ErrorState(
        message: _error!,
        onRetry: () => _load(reset: true),
      );
    }
    if (_events.isEmpty) {
      return SingleChildScrollView( 
        physics: const AlwaysScrollableScrollPhysics(), 
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0), 
          child: EmptyState(
            icon: Icons.event_rounded,
            title: 'No events available',
            description: 'Try a different search or category filter.',
            actionLabel: 'Clear filters',
            onAction: () {
              _searchCtrl.clear();
              _selectedCategoryId = null;
              _load(reset: true);
            },
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView.builder(
        controller: _scrollCtrl,
        padding: const EdgeInsets.only(bottom: 16, top: 4),
        itemCount: _events.length + (_loadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == _events.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final e = _events[i];
          return EventCard(
            event: e,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventDetailScreen(eventId: e.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
