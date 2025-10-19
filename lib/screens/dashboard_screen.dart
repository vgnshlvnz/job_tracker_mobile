import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/theme_provider.dart';
import '../models/application.dart';
import 'application_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _dashboardData;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getDashboardStats();
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDashboardData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        child: _buildBody(theme, isDark),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, bool isDark) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchDashboardData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_dashboardData == null) {
      return const Center(child: Text('No data available'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Overview
          _buildStatsOverview(theme, isDark),
          const SizedBox(height: 24),

          // Status Breakdown
          _buildSectionHeader('Status Breakdown', theme),
          const SizedBox(height: 12),
          _buildStatusBreakdown(theme, isDark),
          const SizedBox(height: 24),

          // Platform Breakdown
          if (_dashboardData!['platform_breakdown'] != null &&
              (_dashboardData!['platform_breakdown'] as Map).isNotEmpty) ...[
            _buildSectionHeader('Application Platforms', theme),
            const SizedBox(height: 12),
            _buildPlatformBreakdown(theme, isDark),
            const SizedBox(height: 24),
          ],

          // Notification Stats
          if (_dashboardData!['notification_counts'] != null) ...[
            _buildSectionHeader('Notifications', theme),
            const SizedBox(height: 12),
            _buildNotificationStats(theme, isDark),
            const SizedBox(height: 24),
          ],

          // Recent Applications
          if (_dashboardData!['recent_applications'] != null &&
              (_dashboardData!['recent_applications'] as List).isNotEmpty) ...[
            _buildSectionHeader('Recent Applications', theme),
            const SizedBox(height: 12),
            _buildRecentApplications(theme),
            const SizedBox(height: 24),
          ],

          // Monthly Trends
          if (_dashboardData!['monthly_trends'] != null &&
              (_dashboardData!['monthly_trends'] as List).isNotEmpty) ...[
            _buildSectionHeader('Monthly Trends', theme),
            const SizedBox(height: 12),
            _buildMonthlyTrends(theme, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsOverview(ThemeData theme, bool isDark) {
    final totalApps = _dashboardData!['total_applications'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.work,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              '$totalApps',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Applications',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatusBreakdown(ThemeData theme, bool isDark) {
    final statusBreakdown = _dashboardData!['status_breakdown'] as Map<String, dynamic>? ?? {};

    if (statusBreakdown.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No status data available'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: statusBreakdown.entries.map((entry) {
            final status = entry.key;
            final count = entry.value as int;
            final color = _getStatusColor(status, isDark);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(status),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPlatformBreakdown(ThemeData theme, bool isDark) {
    final platformBreakdown = _dashboardData!['platform_breakdown'] as Map<String, dynamic>? ?? {};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: platformBreakdown.entries.map((entry) {
            final platform = entry.key;
            final count = entry.value as int;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    _getPlatformIcon(platform),
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_capitalizePlatform(platform)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNotificationStats(ThemeData theme, bool isDark) {
    final notificationCounts = _dashboardData!['notification_counts'] as Map<String, dynamic>? ?? {};
    final upcoming = notificationCounts['upcoming'] ?? 0;
    final expired = notificationCounts['expired'] ?? 0;
    final removed = notificationCounts['removed'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNotificationStat('Upcoming', upcoming, Icons.notifications_active, Colors.blue),
            _buildNotificationStat('Expired', expired, Icons.notification_important, Colors.red),
            _buildNotificationStat('Removed', removed, Icons.delete, Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationStat(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildRecentApplications(ThemeData theme) {
    final recentApps = _dashboardData!['recent_applications'] as List;

    return Card(
      child: Column(
        children: recentApps.map((appData) {
          final app = Application.fromJson(appData);
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
              child: Icon(
                Icons.business,
                color: theme.colorScheme.primary,
              ),
            ),
            title: Text(app.companyName ?? 'Unknown Company'),
            subtitle: Text(app.positionOffered ?? 'No position'),
            trailing: Chip(
              label: Text(
                app.status,
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor: _getStatusColor(app.status, false).withOpacity(0.2),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ApplicationDetailScreen(application: app),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMonthlyTrends(ThemeData theme, bool isDark) {
    final monthlyTrends = _dashboardData!['monthly_trends'] as List;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: monthlyTrends.map((trend) {
            final month = trend['month'] as String;
            final count = trend['count'] as int;
            final maxCount = monthlyTrends
                .map((t) => t['count'] as int)
                .reduce((a, b) => a > b ? a : b);
            final percentage = maxCount > 0 ? (count / maxCount) : 0.0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        month,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '$count',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getStatusColor(String status, bool isDark) {
    switch (status) {
      case 'Applied':
        return isDark ? Colors.blue.shade300 : Colors.blue.shade700;
      case 'Under Review':
        return isDark ? Colors.purple.shade300 : Colors.purple.shade700;
      case 'In Process':
        return isDark ? Colors.orange.shade300 : Colors.orange.shade700;
      case 'Interview Scheduled':
        return isDark ? Colors.cyan.shade300 : Colors.cyan.shade700;
      case 'Interview Completed':
        return isDark ? Colors.teal.shade300 : Colors.teal.shade700;
      case 'Offer Received':
        return isDark ? Colors.lime.shade300 : Colors.lime.shade700;
      case 'Accepted':
        return isDark ? Colors.green.shade300 : Colors.green.shade700;
      case 'Rejected':
        return isDark ? Colors.red.shade300 : Colors.red.shade700;
      case 'Withdrawn':
        return isDark ? Colors.grey.shade400 : Colors.grey.shade600;
      case 'Offer Declined':
        return isDark ? Colors.pink.shade300 : Colors.pink.shade700;
      default:
        return isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'linkedin':
        return Icons.business_center;
      case 'indeed':
        return Icons.work;
      case 'glassdoor':
        return Icons.domain;
      case 'foundit.my':
      case 'foundit':
        return Icons.search;
      case 'jobstreet.my':
      case 'jobstreet':
        return Icons.work_outline;
      case 'direct':
        return Icons.send;
      case 'company_website':
        return Icons.language;
      case 'referral':
        return Icons.people;
      case 'recruiter':
        return Icons.person;
      default:
        return Icons.web;
    }
  }

  String _capitalizePlatform(String platform) {
    // Handle special cases
    if (platform.toLowerCase() == 'foundit.my') return 'Foundit (Malaysia)';
    if (platform.toLowerCase() == 'jobstreet.my') return 'JobStreet (Malaysia)';

    return platform
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
