import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/application_card.dart';
import '../widgets/error_dialog.dart';
import '../services/api_service.dart';
import 'application_detail_screen.dart';
import 'application_form_screen.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final RefreshController _refreshController = RefreshController();
  String? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    // Fetch applications when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationProvider>().fetchApplications();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await context.read<ApplicationProvider>().refreshApplications();
    _refreshController.refreshCompleted();
  }

  void _filterByStatus(String? status) {
    setState(() {
      _selectedStatusFilter = status;
    });
    context.read<ApplicationProvider>().fetchApplications(status: status);
  }

  void _showFilterMenu() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter by Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.all_inclusive),
              title: const Text('All Applications'),
              selected: _selectedStatusFilter == null,
              onTap: () {
                Navigator.pop(ctx);
                _filterByStatus(null);
              },
            ),
            const Divider(),
            ...ApplicationStatus.allStatuses.map((status) {
              final color = AppTheme.getStatusColor(status);
              return ListTile(
                leading: Icon(Icons.circle, color: color, size: 16),
                title: Text(status),
                selected: _selectedStatusFilter == status,
                onTap: () {
                  Navigator.pop(ctx);
                  _filterByStatus(status);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _deleteApplication(int id) async {
    final provider = context.read<ApplicationProvider>();
    final success = await provider.deleteApplication(id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application deleted')),
      );
    } else {
      final error = provider.error ?? 'Unknown error';
      final isNetworkError = error.contains('internet') ||
                            error.contains('network') ||
                            error.contains('connection') ||
                            error.contains('connect');

      if (isNetworkError) {
        ErrorDialogHelper.showNetworkErrorSnackBar(
          context,
          onRetry: () => _deleteApplication(id),
        );
      } else {
        ErrorDialogHelper.showErrorSnackBar(
          context,
          message: error,
          onRetry: () => _deleteApplication(id),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Applications'),
        actions: [
          // Filter button
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (_selectedStatusFilter != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterMenu,
            tooltip: 'Filter',
          ),

          // Theme toggle
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: 'Toggle theme',
              );
            },
          ),
        ],
      ),
      body: Consumer<ApplicationProvider>(
        builder: (context, provider, child) {
          // Loading state
          if (provider.isLoading && provider.applications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (provider.error != null && provider.applications.isEmpty) {
            return _buildErrorState(provider.error!);
          }

          // Empty state
          if (provider.applications.isEmpty) {
            return _buildEmptyState();
          }

          // Applications list with pull-to-refresh
          return Column(
            children: [
              // Status filter indicator
              if (_selectedStatusFilter != null)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Row(
                    children: [
                      Icon(
                        Icons.filter_alt,
                        size: 16,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Filtered by: $_selectedStatusFilter',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _filterByStatus(null),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),

              // Applications count
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Text(
                      '${provider.applications.length} application${provider.applications.length != 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: SmartRefresher(
                  controller: _refreshController,
                  onRefresh: _onRefresh,
                  enablePullDown: true,
                  header: const WaterDropHeader(),
                  child: ListView.builder(
                    itemCount: provider.applications.length,
                    itemBuilder: (context, index) {
                      final application = provider.applications[index];
                      return ApplicationCard(
                        key: ValueKey(application.id), // Add key for better performance
                        application: application,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ApplicationDetailScreen(application: application),
                            ),
                          );
                          // Refresh if application was deleted
                          if (result == true && mounted) {
                            _onRefresh();
                          }
                        },
                        onDelete: () => _deleteApplication(application.id!),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ApplicationFormScreen(),
            ),
          );
          // Refresh if application was created
          if (result == true && mounted) {
            _onRefresh();
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Application',
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.work_off_outlined,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _selectedStatusFilter != null
                ? 'No applications with status:\n$_selectedStatusFilter'
                : 'No job applications yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              if (_selectedStatusFilter != null) {
                _filterByStatus(null);
              } else {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ApplicationFormScreen(),
                  ),
                );
                if (result == true && mounted) {
                  _onRefresh();
                }
              }
            },
            icon: Icon(_selectedStatusFilter != null ? Icons.clear : Icons.add),
            label: Text(_selectedStatusFilter != null ? 'Clear Filter' : 'Add Application'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    // Check if it's a network error
    final isNetworkError = error.contains('internet') ||
                          error.contains('network') ||
                          error.contains('connection') ||
                          error.contains('connect');

    if (isNetworkError) {
      return ErrorStateWidget.network(
        onRetry: () {
          context.read<ApplicationProvider>().fetchApplications(
            status: _selectedStatusFilter,
          );
        },
      );
    }

    return ErrorStateWidget(
      message: 'Error Loading Applications',
      subtitle: error,
      icon: Icons.error_outline,
      onRetry: () {
        context.read<ApplicationProvider>().fetchApplications(
          status: _selectedStatusFilter,
        );
      },
    );
  }
}
