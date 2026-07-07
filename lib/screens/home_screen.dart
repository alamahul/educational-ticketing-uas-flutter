import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/keep_alive_wrapper.dart';
import 'event_list_screen.dart';
import 'order_list_screen.dart';
import 'ticket_list_screen.dart';
import 'profile_screen.dart';

enum HomeTab { events, orders, tickets, profile }

mixin TabTrackingMixin<T extends StatefulWidget> on State<T> {
  HomeTab activeTab = HomeTab.events;

  void setActiveTab(HomeTab tab) {
    setState(() {
      activeTab = tab;
    });
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TabTrackingMixin<HomeScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: activeTab.index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(HomeTab tab) {
    setActiveTab(tab);
    _pageController.animateToPage(
      tab.index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  String _getAppBarTitle(HomeTab tab) {
    switch (tab) {
      case HomeTab.events:
        return 'Educational Events';
      case HomeTab.orders:
        return 'My Orders';
      case HomeTab.tickets:
        return 'My Tickets';
      case HomeTab.profile:
        return 'Account Profile';
    }
  }

  String _getTabSubtitle(HomeTab tab) {
    switch (tab) {
      case HomeTab.events:
        return 'Discover workshops and campus tickets';
      case HomeTab.orders:
        return 'Track your transactions and billing';
      case HomeTab.tickets:
        return 'Show these tickets at the venue gate';
      case HomeTab.profile:
        return 'Manage your profile and settings';
    }
  }

  void _showNotificationAlert() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.white),
            SizedBox(width: 12),
            Text('No new notifications today.'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody(Widget screen, HomeTab tab, String? userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.04),
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${userName ?? 'User'}! 👋',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                _getTabSubtitle(tab),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Theme(
            data: Theme.of(context).copyWith(
              appBarTheme: const AppBarTheme(
                toolbarHeight: 0,
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
            ),
            child: screen,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final userName = user?.name;

    final screens = [
      _buildTabBody(const EventListScreen(), HomeTab.events, userName),
      _buildTabBody(const OrderListScreen(), HomeTab.orders, userName),
      _buildTabBody(const TicketListScreen(), HomeTab.tickets, userName),
      _buildTabBody(const ProfileScreen(), HomeTab.profile, userName),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(activeTab),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: _showNotificationAlert,
          ),
        ],
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        shape: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.15),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setActiveTab(HomeTab.values[index]),
        children: screens.map((s) => KeepAliveWrapper(child: s)).toList(),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Card(
            elevation: 8,
            shadowColor: theme.colorScheme.shadow.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(HomeTab.events, Icons.event_outlined, Icons.event, 'Events'),
                  _buildNavItem(HomeTab.orders, Icons.receipt_long_outlined, Icons.receipt_long, 'Orders', hasBadge: true),
                  _buildNavItem(HomeTab.tickets, Icons.confirmation_number_outlined, Icons.confirmation_number, 'Tickets', hasBadge: true),
                  _buildNavItem(HomeTab.profile, Icons.person_outline, Icons.person, 'Profile'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    HomeTab tab,
    IconData inactiveIcon,
    IconData activeIcon,
    String label, {
    bool hasBadge = false,
  }) {
    final theme = Theme.of(context);
    final isSelected = activeTab == tab;

    return InkWell(
      onTap: () => _onTabSelected(tab),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : inactiveIcon,
                  color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                ),
                if (hasBadge)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
