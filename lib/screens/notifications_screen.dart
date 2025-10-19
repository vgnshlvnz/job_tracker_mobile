import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _selectedDays;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Initial fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchNotifications();
      _fetchCounts();
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      _fetchNotifications();
    }
  }

  String get _currentTab {
    switch (_tabController.index) {
      case 0:
        return 'upcoming';
      case 1:
        return 'expired';
      case 2:
        return 'removed';
      default:
        return 'upcoming';
    }
  }

  Future<void> _fetchNotifications() async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    await provider.fetchNotifications(
      tab: _currentTab,
      days: _currentTab == 'upcoming' ? _selectedDays : null,
    );
  }

  Future<void> _fetchCounts() async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    await provider.fetchCounts();
  }

  Future<void> _refreshAll() async {
    await _fetchNotifications();
    await _fetchCounts();
  }

  void _showDaysFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Days'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Upcoming'),
              leading: Radio<int?>(
                value: null,
                groupValue: _selectedDays,
                onChanged: (value) {
                  setState(() => _selectedDays = value);
                  Navigator.pop(context);
                  _fetchNotifications();
                },
              ),
            ),
            ListTile(
              title: const Text('Next 3 Days'),
              leading: Radio<int?>(
                value: 3,
                groupValue: _selectedDays,
                onChanged: (value) {
                  setState(() => _selectedDays = value);
                  Navigator.pop(context);
                  _fetchNotifications();
                },
              ),
            ),
            ListTile(
              title: const Text('Next 5 Days'),
              leading: Radio<int?>(
                value: 5,
                groupValue: _selectedDays,
                onChanged: (value) {
                  setState(() => _selectedDays = value);
                  Navigator.pop(context);
                  _fetchNotifications();
                },
              ),
            ),
            ListTile(
              title: const Text('Next 7 Days'),
              leading: Radio<int?>(
                value: 7,
                groupValue: _selectedDays,
                onChanged: (value) {
                  setState(() => _selectedDays = value);
                  Navigator.pop(context);
                  _fetchNotifications();
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          // Filter button (only for upcoming tab)
          if (_tabController.index == 0)
            IconButton(
              icon: Badge(
                isLabelVisible: _selectedDays != null,
                label: _selectedDays != null ? Text('$_selectedDays') : null,
                child: const Icon(Icons.filter_list),
              ),
              onPressed: _showDaysFilter,
              tooltip: 'Filter by days',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAll,
            tooltip: 'Refresh',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Consumer<NotificationProvider>(
                builder: (context, provider, _) {
                  final count = provider.counts?.upcoming ?? 0;
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('Upcoming'),
                    ),
                  );
                },
              ),
            ),
            Tab(
              child: Consumer<NotificationProvider>(
                builder: (context, provider, _) {
                  final count = provider.counts?.expired ?? 0;
                  return Badge(
                    isLabelVisible: count > 0,
                    backgroundColor: Colors.red,
                    label: Text('$count'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('Expired'),
                    ),
                  );
                },
              ),
            ),
            Tab(
              child: Consumer<NotificationProvider>(
                builder: (context, provider, _) {
                  final count = provider.counts?.removed ?? 0;
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('Removed'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationList('upcoming'),
          _buildNotificationList('expired'),
          _buildNotificationList('removed'),
        ],
      ),
    );
  }

  Widget _buildNotificationList(String tab) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        // Loading state
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error state
        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error: ${provider.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _refreshAll,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Empty state
        if (provider.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getEmptyIcon(tab),
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  _getEmptyMessage(tab),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _refreshAll,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        // Notifications list
        return RefreshIndicator(
          onRefresh: _refreshAll,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.notifications.length,
            itemBuilder: (context, index) {
              final notification = provider.notifications[index];
              return NotificationCard(
                key: ValueKey(notification.id), // Add key for better performance
                notification: notification,
                onRefresh: _refreshAll,
              );
            },
          ),
        );
      },
    );
  }

  IconData _getEmptyIcon(String tab) {
    switch (tab) {
      case 'upcoming':
        return Icons.notifications_none;
      case 'expired':
        return Icons.notification_important_outlined;
      case 'removed':
        return Icons.delete_outline;
      default:
        return Icons.notifications_none;
    }
  }

  String _getEmptyMessage(String tab) {
    switch (tab) {
      case 'upcoming':
        return _selectedDays != null
            ? 'No notifications in next $_selectedDays days'
            : 'No upcoming notifications';
      case 'expired':
        return 'No expired notifications';
      case 'removed':
        return 'No removed notifications';
      default:
        return 'No notifications';
    }
  }
}
