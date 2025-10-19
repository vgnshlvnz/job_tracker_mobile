import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/notification.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';

class NotificationCard extends StatelessWidget {
  final JobNotification notification;
  final VoidCallback? onRefresh;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final isOverdue = notification.isOverdue();
    final daysUntil = notification.daysUntilScheduled();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: isOverdue ? 4 : 2,
      child: InkWell(
        onTap: () => _showNotificationDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Priority indicator
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(notification.priority, isDark),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Company name
                        if (notification.companyName != null)
                          Text(
                            notification.companyName!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (notification.companyName != null) const SizedBox(height: 4),

                        // Message
                        Text(
                          notification.message,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),

                  // Status icon
                  if (isOverdue)
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 28,
                    )
                  else
                    Icon(
                      Icons.notifications_active,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Date and details
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: isOverdue ? Colors.red : theme.textTheme.bodySmall?.color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatScheduledDate(notification.scheduledDate),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOverdue ? Colors.red : null,
                      fontWeight: isOverdue ? FontWeight.bold : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (daysUntil != 0)
                    Text(
                      isOverdue ? '$daysUntil days overdue' : 'in $daysUntil days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isOverdue ? Colors.red : theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),

              // Position if available
              if (notification.positionOffered != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.work_outline,
                      size: 16,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notification.positionOffered!,
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],

              // Tags
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChip(
                    notification.priority.toUpperCase(),
                    _getPriorityColor(notification.priority, isDark),
                  ),
                  if (notification.notificationType != 'follow_up')
                    _buildChip(
                      notification.notificationType.replaceAll('_', ' '),
                      isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    ),
                ],
              ),

              // Action buttons
              if (notification.status == 'pending') ...[
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Mark Done button
                    TextButton.icon(
                      onPressed: () => _markDone(context),
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Done'),
                    ),
                    const SizedBox(width: 8),

                    // Snooze button
                    TextButton.icon(
                      onPressed: () => _showSnoozeDialog(context),
                      icon: const Icon(Icons.snooze, size: 18),
                      label: const Text('Snooze'),
                    ),
                    const SizedBox(width: 8),

                    // Dismiss button
                    TextButton.icon(
                      onPressed: () => _showDismissDialog(context),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Dismiss'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: _getContrastingTextColor(color),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority, bool isDark) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return isDark ? Colors.red.shade300 : Colors.red.shade700;
      case 'high':
        return isDark ? Colors.orange.shade300 : Colors.orange.shade700;
      case 'medium':
        return isDark ? Colors.blue.shade300 : Colors.blue.shade700;
      case 'low':
        return isDark ? Colors.grey.shade400 : Colors.grey.shade600;
      default:
        return isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    }
  }

  Color _getContrastingTextColor(Color backgroundColor) {
    // Calculate luminance
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  String _formatScheduledDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final targetDate = DateTime(date.year, date.month, date.day);

      if (targetDate == today) {
        return 'Today ${DateFormat('HH:mm').format(date)}';
      } else if (targetDate == today.add(const Duration(days: 1))) {
        return 'Tomorrow ${DateFormat('HH:mm').format(date)}';
      } else if (targetDate == today.subtract(const Duration(days: 1))) {
        return 'Yesterday ${DateFormat('HH:mm').format(date)}';
      } else {
        return DateFormat('MMM dd, yyyy').format(date);
      }
    } catch (e) {
      return dateStr;
    }
  }

  void _showNotificationDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.companyName ?? 'Notification'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Message:', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(notification.message),
              const SizedBox(height: 16),
              if (notification.positionOffered != null) ...[
                Text('Position:', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(notification.positionOffered!),
                const SizedBox(height: 16),
              ],
              Text('Scheduled:', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(_formatScheduledDate(notification.scheduledDate)),
              const SizedBox(height: 16),
              Text('Priority:', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(notification.priority.toUpperCase()),
              const SizedBox(height: 16),
              Text('Type:', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(notification.notificationType.replaceAll('_', ' ')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _markDone(BuildContext context) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);

    try {
      final success = await provider.markNotificationDone(notification.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Marked as done' : 'Failed to mark as done'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        if (success && onRefresh != null) {
          onRefresh!();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showSnoozeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Snooze Notification'),
        content: const Text('How many days would you like to snooze?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _snooze(context, 3);
            },
            child: const Text('3 days'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _snooze(context, 7);
            },
            child: const Text('7 days'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _snooze(context, 14);
            },
            child: const Text('14 days'),
          ),
        ],
      ),
    );
  }

  Future<void> _snooze(BuildContext context, int days) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);

    try {
      final success = await provider.snoozeNotification(notification.id!, days);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Snoozed for $days days' : 'Failed to snooze'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        if (success && onRefresh != null) {
          onRefresh!();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showDismissDialog(BuildContext context) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dismiss Notification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to dismiss this notification?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _dismiss(context, reasonController.text.isEmpty ? null : reasonController.text);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  Future<void> _dismiss(BuildContext context, String? reason) async {
    final provider = Provider.of<NotificationProvider>(context, listen: false);

    try {
      final success = await provider.dismissNotification(notification.id!, reason: reason);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Notification dismissed' : 'Failed to dismiss'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        if (success && onRefresh != null) {
          onRefresh!();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
