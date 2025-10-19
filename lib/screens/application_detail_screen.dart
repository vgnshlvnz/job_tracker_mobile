import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/application.dart';
import '../models/notification.dart';
import '../providers/application_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import 'application_form_screen.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final Application application;

  const ApplicationDetailScreen({
    super.key,
    required this.application,
  });

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  late Application _application;
  bool _isLoading = false;
  List<JobNotification> _notifications = [];
  bool _notificationsLoading = false;

  // Checklist state
  final Map<String, bool> _checklist = {
    'research_company': false,
    'customize_resume': false,
    'write_cover_letter': false,
    'prepare_portfolio': false,
    'follow_up_1week': false,
    'follow_up_2weeks': false,
    'interview_prep': false,
    'thank_you_email': false,
  };

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _loadNotifications();
  }

  Future<void> _refreshApplication() async {
    if (_application.id == null) return;

    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<ApplicationProvider>(context, listen: false);
      final updated = await provider.fetchApplicationById(_application.id!);
      if (updated != null) {
        setState(() => _application = updated);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_application.id == null) return;

    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<ApplicationProvider>(context, listen: false);
      await provider.updateApplicationStatus(_application.id!, newStatus);

      setState(() {
        _application = _application.copyWith(status: newStatus);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteApplication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Application'),
        content: const Text('Are you sure you want to delete this application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final provider = Provider.of<ApplicationProvider>(context, listen: false);
      await provider.deleteApplication(_application.id!);

      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate deletion
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  Future<void> _editApplication() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ApplicationFormScreen(application: _application),
      ),
    );

    if (result == true) {
      _refreshApplication();
    }
  }

  // Load notifications for this application
  Future<void> _loadNotifications() async {
    if (_application.id == null) return;

    setState(() => _notificationsLoading = true);

    try {
      final allNotifications = await ApiService.getNotifications(tab: 'upcoming');
      setState(() {
        _notifications = allNotifications
            .where((n) => n.applicationId == _application.id)
            .toList();
        _notificationsLoading = false;
      });
    } catch (e) {
      setState(() => _notificationsLoading = false);
    }
  }

  // Quick Actions
  void _makePhoneCall() {
    if (_application.contactNumber == null || _application.contactNumber!.isEmpty) {
      _showMessage('No contact number available');
      return;
    }
    _showMessage('Opening dialer: ${_application.contactNumber}');
    // In production: use url_launcher package
    // await launchUrl(Uri.parse('tel:${_application.contactNumber}'));
  }

  void _sendEmail() {
    // Extract email from contact info or notes
    _showMessage('Email feature coming soon');
    // In production: use url_launcher package
    // await launchUrl(Uri.parse('mailto:contact@company.com'));
  }

  void _openWebsite() {
    _showMessage('Website feature coming soon');
    // In production: use url_launcher package
    // await launchUrl(Uri.parse('https://company.com'));
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _showMessage('$label copied to clipboard');
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  // Status change suggestions
  String? _getStatusSuggestion() {
    if (_application.createdAt == null) return null;

    try {
      final created = DateTime.parse(_application.createdAt!);
      final daysSince = DateTime.now().difference(created).inDays;
      final status = _application.status;

      if (status == 'Applied' && daysSince >= 7) {
        return 'It\'s been $daysSince days since you applied. Consider following up?';
      } else if (status == 'Interview Scheduled' && daysSince >= 3) {
        return 'Prepare for your interview! It\'s been scheduled for $daysSince days.';
      } else if (status == 'Interview Completed' && daysSince >= 2) {
        return 'Send a thank you email if you haven\'t already.';
      }
    } catch (e) {
      return null;
    }

    return null;
  }

  // Parse custom fields
  Map<String, dynamic> _parseCustomFields() {
    if (_application.customFields == null) return {};
    return _application.customFields!;
  }

  String? _getJobResponsibilities() {
    final fields = _parseCustomFields();
    return fields['major_duties'] ?? fields['job_responsibilities'] ?? fields['responsibilities'];
  }

  String? _getBenefits() {
    final fields = _parseCustomFields();
    final benefits = fields['benefits'];
    if (benefits == null || benefits == 'N/A') return null;
    return benefits;
  }

  String? _getWorkType() {
    final fields = _parseCustomFields();
    return fields['work_type'] ?? fields['employment_type'];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(_application.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _isLoading ? null : _editApplication,
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _isLoading ? null : _deleteApplication,
            tooltip: 'Delete',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshApplication,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshApplication,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header card with company and position
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _application.companyName ?? 'Unknown Company',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _application.positionOffered ?? 'No position specified',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            // Status chip
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildStatusChip(statusColor),
                                if (_application.notificationCount != null &&
                                    _application.notificationCount! > 0)
                                  Chip(
                                    label: Text(
                                      '${_application.notificationCount} notification${_application.notificationCount! > 1 ? 's' : ''}',
                                    ),
                                    avatar: Icon(
                                      Icons.notifications,
                                      size: 18,
                                      color: _application.hasOverdue == true
                                          ? Colors.red
                                          : Colors.blue,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick Action Buttons
                    _buildQuickActions(),
                    const SizedBox(height: 16),

                    // Status Suggestion
                    if (_getStatusSuggestion() != null) ...[
                      _buildStatusSuggestion(_getStatusSuggestion()!),
                      const SizedBox(height: 16),
                    ],

                    // Enhanced Notifications Section
                    _buildNotificationsSection(),
                    const SizedBox(height: 16),

                    // Application Checklist
                    _buildChecklistSection(),
                    const SizedBox(height: 16),

                    // Basic Information
                    _buildSectionCard(
                      'Basic Information',
                      [
                        _buildInfoRow('Application Type', _application.applicationType),
                        _buildInfoRow('Application Date', _formatDate(_application.applicationDate)),
                        _buildInfoRow('Created At', _formatDate(_application.createdAt)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Contact Information
                    if (_hasContactInfo())
                      _buildSectionCard(
                        'Contact Information',
                        [
                          _buildInfoRow('Contact Name', _application.contactName),
                          _buildInfoRow('Contact Number', _application.contactNumber),
                          _buildInfoRow('Contact Method', _application.contactMethod),
                        ],
                      ),
                    if (_hasContactInfo()) const SizedBox(height: 16),

                    // Job Details
                    _buildSectionCard(
                      'Job Details',
                      [
                        _buildInfoRow('Salary Offered', _application.salaryOffered),
                        _buildInfoRow('Roles', _application.roles),
                        _buildInfoRow('Skill Sets', _application.skillSets),
                        _buildInfoRow('Requestor Company', _application.requestorCompany),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Description
                    if (_application.jobDescription != null && _application.jobDescription!.isNotEmpty)
                      _buildSectionCard(
                        'Job Description',
                        [
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _application.jobDescription!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    if (_application.jobDescription != null && _application.jobDescription!.isNotEmpty)
                      const SizedBox(height: 16),

                    // Job Responsibilities (from custom fields)
                    if (_getJobResponsibilities() != null)
                      _buildJobResponsibilitiesSection(),
                    if (_getJobResponsibilities() != null)
                      const SizedBox(height: 16),

                    // Benefits (from custom fields)
                    if (_getBenefits() != null)
                      _buildBenefitsSection(),
                    if (_getBenefits() != null)
                      const SizedBox(height: 16),

                    // Custom Fields Display
                    if (_parseCustomFields().isNotEmpty)
                      _buildCustomFieldsSection(),
                    if (_parseCustomFields().isNotEmpty)
                      const SizedBox(height: 16),

                    // Communication
                    if (_hasCommunicationInfo())
                      _buildSectionCard(
                        'Communication',
                        [
                          _buildInfoRow('Details Requested', _application.detailsRequested),
                          _buildInfoRow('Details Provided', _application.detailsProvided),
                        ],
                      ),
                    if (_hasCommunicationInfo()) const SizedBox(height: 16),

                    // Submission Details
                    if (_application.submissionDetails != null && _application.submissionDetails!.isNotEmpty)
                      _buildSectionCard(
                        'Submission Details',
                        [
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _application.submissionDetails!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    if (_application.submissionDetails != null && _application.submissionDetails!.isNotEmpty)
                      const SizedBox(height: 16),

                    // CV/Resume Enhanced Section
                    if (_application.cvFilename != null && _application.cvFilename!.isNotEmpty)
                      _buildCVSection(),
                    if (_application.cvFilename != null && _application.cvFilename!.isNotEmpty)
                      const SizedBox(height: 16),

                    // Update Status button
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _showStatusDialog,
                        icon: const Icon(Icons.update),
                        label: const Text('Update Status'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatusChip(Color color) {
    return Chip(
      label: Text(
        _application.status,
        style: const TextStyle(color: Colors.white),
      ),
      backgroundColor: color,
      avatar: const Icon(
        Icons.check_circle,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  bool _hasContactInfo() {
    return (_application.contactName != null && _application.contactName!.isNotEmpty) ||
        (_application.contactNumber != null && _application.contactNumber!.isNotEmpty) ||
        (_application.contactMethod != null && _application.contactMethod!.isNotEmpty);
  }

  bool _hasCommunicationInfo() {
    return (_application.detailsRequested != null && _application.detailsRequested!.isNotEmpty) ||
        (_application.detailsProvided != null && _application.detailsProvided!.isNotEmpty);
  }

  void _showStatusDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Status'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ApplicationStatus.allStatuses.map((status) {
              final isCurrentStatus = status == _application.status;
              final color = _getStatusColor(status);

              return ListTile(
                title: Text(status),
                leading: Icon(
                  isCurrentStatus ? Icons.check_circle : Icons.circle_outlined,
                  color: color,
                ),
                selected: isCurrentStatus,
                onTap: () {
                  Navigator.pop(context);
                  if (!isCurrentStatus) {
                    _updateStatus(status);
                  }
                },
              );
            }).toList(),
          ),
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

  Color _getStatusColor(String status) {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;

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

  // Build Quick Action Buttons
  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildActionChip(
                  icon: Icons.phone,
                  label: 'Call',
                  onTap: _makePhoneCall,
                  enabled: _application.contactNumber != null &&
                      _application.contactNumber!.isNotEmpty,
                ),
                _buildActionChip(
                  icon: Icons.email,
                  label: 'Email',
                  onTap: _sendEmail,
                ),
                _buildActionChip(
                  icon: Icons.language,
                  label: 'Website',
                  onTap: _openWebsite,
                ),
                _buildActionChip(
                  icon: Icons.content_copy,
                  label: 'Copy Company',
                  onTap: () => _copyToClipboard(
                    _application.companyName ?? '',
                    'Company name',
                  ),
                ),
                _buildActionChip(
                  icon: Icons.content_copy,
                  label: 'Copy Position',
                  onTap: () => _copyToClipboard(
                    _application.positionOffered ?? '',
                    'Position',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: enabled ? onTap : null,
      backgroundColor: enabled
          ? Theme.of(context).colorScheme.primaryContainer
          : Colors.grey.shade300,
    );
  }

  // Build Status Suggestion
  Widget _buildStatusSuggestion(String suggestion) {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.orange.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                suggestion,
                style: TextStyle(color: Colors.orange.shade900),
              ),
            ),
            TextButton(
              onPressed: _showStatusDialog,
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  // Build Enhanced Notifications Section
  Widget _buildNotificationsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Related Notifications',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (_notificationsLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(
                    '${_notifications.length}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
              ],
            ),
            const Divider(),
            if (_notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text('No notifications for this application'),
                ),
              )
            else
              ..._notifications.map((notif) => _buildNotificationItem(notif)),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(JobNotification notification) {
    final isOverdue = notification.isOverdue();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isOverdue ? Icons.warning_amber : Icons.notifications,
        color: isOverdue ? Colors.red : Colors.blue,
      ),
      title: Text(
        notification.message,
        style: TextStyle(
          fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        _formatDate(notification.scheduledDate),
        style: TextStyle(
          color: isOverdue ? Colors.red : null,
        ),
      ),
      trailing: Chip(
        label: Text(
          notification.priority.toUpperCase(),
          style: const TextStyle(fontSize: 10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  // Build Checklist Section
  Widget _buildChecklistSection() {
    final completedCount = _checklist.values.where((v) => v).length;
    final totalCount = _checklist.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Application Checklist',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '$completedCount/$totalCount',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: totalCount > 0 ? completedCount / totalCount : 0,
            ),
            const Divider(),
            _buildChecklistItem(
              'research_company',
              'Research company culture and values',
            ),
            _buildChecklistItem(
              'customize_resume',
              'Customize resume for this position',
            ),
            _buildChecklistItem(
              'write_cover_letter',
              'Write tailored cover letter',
            ),
            _buildChecklistItem(
              'prepare_portfolio',
              'Prepare portfolio/work samples',
            ),
            const Divider(),
            Text(
              'Post-Application',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            _buildChecklistItem(
              'follow_up_1week',
              'Follow up after 1 week',
            ),
            _buildChecklistItem(
              'follow_up_2weeks',
              'Follow up after 2 weeks',
            ),
            _buildChecklistItem(
              'interview_prep',
              'Prepare for interview',
            ),
            _buildChecklistItem(
              'thank_you_email',
              'Send thank you email',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem(String key, String title) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title),
      value: _checklist[key] ?? false,
      onChanged: (value) {
        setState(() {
          _checklist[key] = value ?? false;
        });
      },
    );
  }

  // Build Job Responsibilities Section
  Widget _buildJobResponsibilitiesSection() {
    final responsibilities = _getJobResponsibilities();
    if (responsibilities == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.work_outline, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Job Responsibilities & Requirements',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildExpandableText(responsibilities, maxLines: 10),
          ],
        ),
      ),
    );
  }

  // Build Benefits Section
  Widget _buildBenefitsSection() {
    final benefits = _getBenefits();
    if (benefits == null) return const SizedBox.shrink();

    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.card_giftcard, color: Colors.green.shade700),
                const SizedBox(width: 8),
                Text(
                  'Benefits',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              benefits,
              style: TextStyle(color: Colors.green.shade900),
            ),
          ],
        ),
      ),
    );
  }

  // Build Custom Fields Section
  Widget _buildCustomFieldsSection() {
    final fields = _parseCustomFields();
    if (fields.isEmpty) return const SizedBox.shrink();

    // Filter out fields already displayed elsewhere
    final filteredFields = Map<String, dynamic>.from(fields);
    filteredFields.remove('major_duties');
    filteredFields.remove('job_responsibilities');
    filteredFields.remove('responsibilities');
    filteredFields.remove('benefits');
    filteredFields.remove('name_of_application');
    filteredFields.remove('job_offered');

    if (filteredFields.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Additional Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            ...filteredFields.entries.map<Widget>((entry) {
              final key = entry.key.split('_').map((word) =>
                word[0].toUpperCase() + word.substring(1)
              ).join(' ');
              final value = entry.value?.toString() ?? 'N/A';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 140,
                      child: Text(
                        key,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(child: Text(value)),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // Build Enhanced CV Section
  Widget _buildCVSection() {
    final cvPath = _application.cvFilename ?? '';
    final fileName = cvPath.split('/').last;
    final isPDF = fileName.toLowerCase().endsWith('.pdf');
    final isWord = fileName.toLowerCase().endsWith('.docx') || fileName.toLowerCase().endsWith('.doc');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isPDF ? Icons.picture_as_pdf : Icons.description,
                  color: isPDF ? Colors.red : Colors.blue,
                ),
                const SizedBox(width: 8),
                Text(
                  'CV/Resume',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),

            // File info
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 60,
                height: 80,
                decoration: BoxDecoration(
                  color: isPDF ? Colors.red.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isPDF ? Colors.red.shade200 : Colors.blue.shade200),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isPDF ? Icons.picture_as_pdf : Icons.description,
                      color: isPDF ? Colors.red : Colors.blue,
                      size: 32,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isPDF ? 'PDF' : isWord ? 'DOC' : 'FILE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isPDF ? Colors.red : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              title: Text(
                fileName,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text('Location: $cvPath'),
            ),

            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showMessage('File path: $cvPath\n\nThe file is stored on the backend server.');
                    },
                    icon: const Icon(Icons.info_outline),
                    label: const Text('File Info'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade50,
                      foregroundColor: Colors.blue.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _copyToClipboard(cvPath, 'File path');
                    },
                    icon: const Icon(Icons.content_copy),
                    label: const Text('Copy Path'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      foregroundColor: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // PDF preview placeholder
            if (isPDF)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.amber.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'PDF viewing requires file download. The file is available on the backend server at the path shown above.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Build Expandable Text Widget
  Widget _buildExpandableText(String text, {int maxLines = 5}) {
    return _ExpandableTextState(
      text: text,
      maxLines: maxLines,
      isOverflowing: text.split('\n').length > maxLines || text.length > 500,
    );
  }
}

// Expandable Text State Widget
class _ExpandableTextState extends StatefulWidget {
  final String text;
  final int maxLines;
  final bool isOverflowing;

  const _ExpandableTextState({
    required this.text,
    required this.maxLines,
    required this.isOverflowing,
  });

  @override
  State<_ExpandableTextState> createState() => __ExpandableTextStateState();
}

class __ExpandableTextStateState extends State<_ExpandableTextState> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: _isExpanded ? null : widget.maxLines,
          overflow: _isExpanded ? null : TextOverflow.ellipsis,
        ),
        if (widget.isOverflowing)
          TextButton(
            onPressed: () {
              setState(() => _isExpanded = !_isExpanded);
            },
            child: Text(_isExpanded ? 'Show less' : 'Read more'),
          ),
      ],
    );
  }
}
