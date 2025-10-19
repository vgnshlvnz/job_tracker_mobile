import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';

class ApplicationFormScreen extends StatefulWidget {
  final Application? application; // null for new, non-null for edit

  const ApplicationFormScreen({
    super.key,
    this.application,
  });

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form controllers
  late TextEditingController _companyNameController;
  late TextEditingController _positionController;
  late TextEditingController _salaryController;
  late TextEditingController _jobDescriptionController;
  late TextEditingController _rolesController;
  late TextEditingController _skillSetsController;
  late TextEditingController _contactNameController;
  late TextEditingController _contactNumberController;
  late TextEditingController _contactMethodController;
  late TextEditingController _detailsRequestedController;
  late TextEditingController _detailsProvidedController;
  late TextEditingController _submissionDetailsController;
  late TextEditingController _requestorCompanyController;

  // Form values
  String _applicationType = 'direct';
  String _status = 'Applied';
  DateTime _applicationDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing values if editing
    final app = widget.application;
    _companyNameController = TextEditingController(text: app?.companyName ?? '');
    _positionController = TextEditingController(text: app?.positionOffered ?? '');
    _salaryController = TextEditingController(text: app?.salaryOffered ?? '');
    _jobDescriptionController = TextEditingController(text: app?.jobDescription ?? '');
    _rolesController = TextEditingController(text: app?.roles ?? '');
    _skillSetsController = TextEditingController(text: app?.skillSets ?? '');
    _contactNameController = TextEditingController(text: app?.contactName ?? '');
    _contactNumberController = TextEditingController(text: app?.contactNumber ?? '');
    _contactMethodController = TextEditingController(text: app?.contactMethod ?? '');
    _detailsRequestedController = TextEditingController(text: app?.detailsRequested ?? '');
    _detailsProvidedController = TextEditingController(text: app?.detailsProvided ?? '');
    _submissionDetailsController = TextEditingController(text: app?.submissionDetails ?? '');
    _requestorCompanyController = TextEditingController(text: app?.requestorCompany ?? '');

    // Set initial values
    if (app != null) {
      _applicationType = app.applicationType;
      _status = app.status;
      if (app.applicationDate != null && app.applicationDate!.isNotEmpty) {
        try {
          _applicationDate = DateTime.parse(app.applicationDate!);
        } catch (e) {
          _applicationDate = DateTime.now();
        }
      }
    }
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _jobDescriptionController.dispose();
    _rolesController.dispose();
    _skillSetsController.dispose();
    _contactNameController.dispose();
    _contactNumberController.dispose();
    _contactMethodController.dispose();
    _detailsRequestedController.dispose();
    _detailsProvidedController.dispose();
    _submissionDetailsController.dispose();
    _requestorCompanyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _applicationDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _applicationDate = picked);
    }
  }

  Future<void> _saveApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final application = Application(
        id: widget.application?.id,
        applicationType: _applicationType,
        companyName: _companyNameController.text.trim(),
        positionOffered: _positionController.text.trim(),
        salaryOffered: _salaryController.text.trim().isEmpty ? null : _salaryController.text.trim(),
        jobDescription: _jobDescriptionController.text.trim().isEmpty ? null : _jobDescriptionController.text.trim(),
        roles: _rolesController.text.trim().isEmpty ? null : _rolesController.text.trim(),
        skillSets: _skillSetsController.text.trim().isEmpty ? null : _skillSetsController.text.trim(),
        contactName: _contactNameController.text.trim().isEmpty ? null : _contactNameController.text.trim(),
        contactNumber: _contactNumberController.text.trim().isEmpty ? null : _contactNumberController.text.trim(),
        contactMethod: _contactMethodController.text.trim().isEmpty ? null : _contactMethodController.text.trim(),
        detailsRequested: _detailsRequestedController.text.trim().isEmpty ? null : _detailsRequestedController.text.trim(),
        detailsProvided: _detailsProvidedController.text.trim().isEmpty ? null : _detailsProvidedController.text.trim(),
        submissionDetails: _submissionDetailsController.text.trim().isEmpty ? null : _submissionDetailsController.text.trim(),
        requestorCompany: _requestorCompanyController.text.trim().isEmpty ? null : _requestorCompanyController.text.trim(),
        status: _status,
        applicationDate: DateFormat('yyyy-MM-dd').format(_applicationDate),
      );

      final provider = Provider.of<ApplicationProvider>(context, listen: false);

      final success = widget.application == null
          ? await provider.createApplication(application) != null
          : await provider.updateApplication(widget.application!.id!, application);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.application == null
                ? 'Application created successfully'
                : 'Application updated successfully'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${widget.application == null ? 'create' : 'update'} application'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.application != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Application' : 'New Application'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveApplication,
              tooltip: 'Save',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionHeader('Basic Information'),
              const SizedBox(height: 16),

              TextFormField(
                controller: _companyNameController,
                decoration: const InputDecoration(
                  labelText: 'Company Name *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Company name is required';
                  }
                  return null;
                },
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _positionController,
                decoration: const InputDecoration(
                  labelText: 'Position *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Position is required';
                  }
                  return null;
                },
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              // Application Type
              DropdownButtonFormField<String>(
                value: _applicationType,
                decoration: const InputDecoration(
                  labelText: 'Application Type',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'direct', child: Text('Direct')),
                  DropdownMenuItem(value: 'linkedin', child: Text('LinkedIn')),
                  DropdownMenuItem(value: 'indeed', child: Text('Indeed')),
                  DropdownMenuItem(value: 'glassdoor', child: Text('Glassdoor')),
                  DropdownMenuItem(value: 'foundit.my', child: Text('Foundit (Malaysia)')),
                  DropdownMenuItem(value: 'jobstreet.my', child: Text('JobStreet (Malaysia)')),
                  DropdownMenuItem(value: 'company_website', child: Text('Company Website')),
                  DropdownMenuItem(value: 'referral', child: Text('Referral')),
                  DropdownMenuItem(value: 'recruiter', child: Text('Recruiter')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: _isLoading ? null : (value) {
                  setState(() => _applicationType = value!);
                },
              ),
              const SizedBox(height: 16),

              // Status
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                items: ApplicationStatus.allStatuses.map((status) {
                  return DropdownMenuItem(value: status, child: Text(status));
                }).toList(),
                onChanged: _isLoading ? null : (value) {
                  setState(() => _status = value!);
                },
              ),
              const SizedBox(height: 16),

              // Application Date
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Application Date'),
                subtitle: Text(DateFormat('MMM dd, yyyy').format(_applicationDate)),
                trailing: const Icon(Icons.edit),
                onTap: _isLoading ? null : _selectDate,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              const SizedBox(height: 24),

              // Job Details Section
              _buildSectionHeader('Job Details'),
              const SizedBox(height: 16),

              TextFormField(
                controller: _salaryController,
                decoration: const InputDecoration(
                  labelText: 'Salary Offered',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  hintText: 'e.g., \$80,000 - \$100,000',
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _rolesController,
                decoration: const InputDecoration(
                  labelText: 'Roles',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment),
                  hintText: 'Main responsibilities',
                ),
                maxLines: 2,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _skillSetsController,
                decoration: const InputDecoration(
                  labelText: 'Required Skills',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star),
                  hintText: 'e.g., Python, AWS, Docker',
                ),
                maxLines: 2,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _jobDescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Job Description',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Detailed job description',
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 24),

              // Contact Information Section
              _buildSectionHeader('Contact Information (Optional)'),
              const SizedBox(height: 16),

              TextFormField(
                controller: _contactNameController,
                decoration: const InputDecoration(
                  labelText: 'Contact Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _contactNumberController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _contactMethodController,
                decoration: const InputDecoration(
                  labelText: 'Contact Method',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.contact_mail),
                  hintText: 'e.g., Email, Phone, LinkedIn',
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 24),

              // Additional Information Section
              _buildSectionHeader('Additional Information (Optional)'),
              const SizedBox(height: 16),

              TextFormField(
                controller: _requestorCompanyController,
                decoration: const InputDecoration(
                  labelText: 'Requestor Company',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business_center),
                  hintText: 'If different from company',
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _detailsRequestedController,
                decoration: const InputDecoration(
                  labelText: 'Details Requested',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.question_answer),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _detailsProvidedController,
                decoration: const InputDecoration(
                  labelText: 'Details Provided',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.check_circle_outline),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _submissionDetailsController,
                decoration: const InputDecoration(
                  labelText: 'Submission Details',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                  hintText: 'Any notes about the submission',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveApplication,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(isEditing ? 'Update Application' : 'Create Application'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
