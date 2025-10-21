import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cv_record.dart';
import '../providers/cv_provider.dart';
import 'cv_upload_screen.dart';

class CVTrackingScreen extends StatefulWidget {
  const CVTrackingScreen({super.key});

  @override
  State<CVTrackingScreen> createState() => _CVTrackingScreenState();
}

class _CVTrackingScreenState extends State<CVTrackingScreen> {
  JobPlatform? _selectedPlatform;
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Tracking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            tooltip: 'Upload CV',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CVUploadScreen(),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filterStatus = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All CVs'),
              ),
              const PopupMenuItem(
                value: 'sent',
                child: Text('Sent Only'),
              ),
              const PopupMenuItem(
                value: 'modified',
                child: Text('Modified (Not Sent)'),
              ),
              const PopupMenuItem(
                value: 'draft',
                child: Text('Draft Only'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<CVProvider>(
        builder: (context, cvProvider, _) {
          if (cvProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          List<CVRecord> records = _getFilteredRecords(cvProvider);

          if (records.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No CV records found',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first CV record to get started',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Platform filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All Platforms'),
                      selected: _selectedPlatform == null,
                      onSelected: (selected) {
                        setState(() => _selectedPlatform = null);
                      },
                    ),
                    const SizedBox(width: 8),
                    ...JobPlatform.values.map((platform) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(platform.displayName),
                            selected: _selectedPlatform == platform,
                            onSelected: (selected) {
                              setState(() {
                                _selectedPlatform = selected ? platform : null;
                              });
                            },
                          ),
                        )),
                  ],
                ),
              ),
              // CV Records List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return _CVRecordCard(record: record);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<CVRecord> _getFilteredRecords(CVProvider provider) {
    List<CVRecord> records = provider.cvRecords;

    // Filter by platform
    if (_selectedPlatform != null) {
      records = records.where((r) => r.platform == _selectedPlatform).toList();
    }

    // Filter by status
    switch (_filterStatus) {
      case 'sent':
        records = records.where((r) => r.isSent).toList();
        break;
      case 'modified':
        records = records.where((r) => r.isModified && !r.isSent).toList();
        break;
      case 'draft':
        records = records.where((r) => !r.isModified && !r.isSent).toList();
        break;
      default:
        break;
    }

    return records;
  }
}

class _CVRecordCard extends StatelessWidget {
  final CVRecord record;

  const _CVRecordCard({required this.record});

  Color _getPlatformColor(JobPlatform platform) {
    switch (platform) {
      case JobPlatform.foundit:
        return Colors.blue;
      case JobPlatform.jobstreet:
        return Colors.purple;
      case JobPlatform.linkedin:
        return Colors.indigo;
    }
  }

  IconData _getPlatformIcon(JobPlatform platform) {
    switch (platform) {
      case JobPlatform.foundit:
        return Icons.search;
      case JobPlatform.jobstreet:
        return Icons.work;
      case JobPlatform.linkedin:
        return Icons.people;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final platformColor = _getPlatformColor(record.platform);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // TODO: Navigate to CV details/edit screen
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with platform badge and status
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: platformColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: platformColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getPlatformIcon(record.platform),
                          size: 16,
                          color: platformColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          record.platform.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: platformColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _StatusChip(
                    label: record.statusSummary,
                    color: record.isSent
                        ? Colors.green
                        : record.isModified
                            ? Colors.orange
                            : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Application name
              Text(
                record.applicationName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Status details
              Row(
                children: [
                  Expanded(
                    child: _InfoRow(
                      icon: Icons.edit,
                      label: 'Modified',
                      value: record.formattedModifiedDate,
                      color: record.isModified ? Colors.orange : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _InfoRow(
                      icon: Icons.send,
                      label: 'Sent',
                      value: record.formattedSentDate,
                      color: record.isSent ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Next follow up
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Next Follow-up',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            record.nextFollowUp,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Notes (if available)
              if (record.notes != null && record.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.note_outlined,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        record.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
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
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
