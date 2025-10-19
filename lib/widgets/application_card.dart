import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/application.dart';
import '../providers/theme_provider.dart';

class ApplicationCard extends StatelessWidget {
  final Application application;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Function(String)? onStatusChange;

  const ApplicationCard({
    super.key,
    required this.application,
    this.onTap,
    this.onDelete,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = AppTheme.getStatusColor(application.status);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Company name and status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      application.companyName ?? 'Unknown Company',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(statusColor),
                ],
              ),

              const SizedBox(height: 8),

              // Position
              if (application.positionOffered != null)
                Text(
                  application.positionOffered!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),

              const SizedBox(height: 12),

              // Info chips row
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Application type
                  _buildInfoChip(
                    context,
                    Icons.work_outline,
                    application.applicationType,
                  ),

                  // Application date
                  if (application.applicationDate != null)
                    _buildInfoChip(
                      context,
                      Icons.calendar_today,
                      _formatDate(application.applicationDate!),
                    ),

                  // Notification indicator
                  if (application.notificationCount != null &&
                      application.notificationCount! > 0)
                    _buildNotificationChip(context),

                  // Salary (if available)
                  if (application.salaryOffered != null &&
                      application.salaryOffered!.isNotEmpty)
                    _buildInfoChip(
                      context,
                      Icons.attach_money,
                      application.salaryOffered!,
                    ),
                ],
              ),

              // Actions row
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Delete button
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: theme.colorScheme.error,
                      onPressed: () => _confirmDelete(context),
                      tooltip: 'Delete',
                    ),

                  // View details button
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Details'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(Color statusColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor, width: 1.5),
      ),
      child: Text(
        application.status,
        style: TextStyle(
          color: statusColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildNotificationChip(BuildContext context) {
    final hasOverdue = application.hasOverdue ?? false;
    final color = hasOverdue ? Colors.red : Colors.orange;

    return Chip(
      avatar: Icon(
        hasOverdue ? Icons.notification_important : Icons.notifications_active,
        size: 16,
        color: color,
      ),
      label: Text(
        '${application.notificationCount} reminder${application.notificationCount! > 1 ? 's' : ''}',
        style: TextStyle(fontSize: 12, color: color),
      ),
      backgroundColor: color.withOpacity(0.1),
      visualDensity: VisualDensity.compact,
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, y').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Application'),
        content: Text(
          'Are you sure you want to delete the application for ${application.companyName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
