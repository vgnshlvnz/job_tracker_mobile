import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/file_upload_service.dart';

class CVUploadScreen extends StatefulWidget {
  const CVUploadScreen({super.key});

  @override
  State<CVUploadScreen> createState() => _CVUploadScreenState();
}

class _CVUploadScreenState extends State<CVUploadScreen> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  List<Map<String, dynamic>> _uploadedCVs = [];
  bool _isLoading = true;

  final TextEditingController _notesController = TextEditingController();
  String _selectedPlatform = 'General';
  final List<String> _platforms = [
    'General',
    'Foundit.my',
    'JobStreet',
    'LinkedIn',
    'Indeed',
    'Glassdoor',
  ];

  @override
  void initState() {
    super.initState();
    _loadUploadedCVs();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadUploadedCVs() async {
    setState(() => _isLoading = true);
    final cvs = await FileUploadService.getUploadedCVs();
    setState(() {
      _uploadedCVs = cvs;
      _isLoading = false;
    });
  }

  Future<void> _pickFile() async {
    final file = await FileUploadService.pickCVFile();
    if (file != null) {
      // Validate file size
      if (!FileUploadService.isFileSizeValid(file.size)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File size must be less than 10MB'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() => _selectedFile = file);
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file first')),
      );
      return;
    }

    setState(() => _isUploading = true);

    final result = await FileUploadService.uploadCV(
      file: _selectedFile!,
      platform: _selectedPlatform,
      notes: _notesController.text.trim(),
    );

    setState(() => _isUploading = false);

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CV uploaded successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Reset form
      setState(() {
        _selectedFile = null;
        _notesController.clear();
        _selectedPlatform = 'General';
      });

      // Reload CVs
      _loadUploadedCVs();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to upload CV. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteCV(String cvId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete CV'),
        content: const Text('Are you sure you want to delete this CV?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await FileUploadService.deleteCV(cvId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV deleted successfully')),
        );
        _loadUploadedCVs();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Upload'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Upload Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Upload New CV',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // File Picker Button
                    OutlinedButton.icon(
                      onPressed: _isUploading ? null : _pickFile,
                      icon: const Icon(Icons.attach_file),
                      label: Text(
                        _selectedFile == null
                            ? 'Select CV File (PDF, DOC, DOCX)'
                            : _selectedFile!.name,
                      ),
                    ),

                    if (_selectedFile != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Size: ${FileUploadService.getFileSize(_selectedFile!.size)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Platform Selector
                    DropdownButtonFormField<String>(
                      value: _selectedPlatform,
                      decoration: const InputDecoration(
                        labelText: 'Platform',
                        border: OutlineInputBorder(),
                      ),
                      items: _platforms.map((platform) {
                        return DropdownMenuItem(
                          value: platform,
                          child: Text(platform),
                        );
                      }).toList(),
                      onChanged: _isUploading
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedPlatform = value);
                              }
                            },
                    ),

                    const SizedBox(height: 16),

                    // Notes Field
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Add any notes about this CV version',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      enabled: !_isUploading,
                    ),

                    const SizedBox(height: 16),

                    // Upload Button
                    FilledButton.icon(
                      onPressed: _isUploading ? null : _uploadFile,
                      icon: _isUploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.cloud_upload),
                      label: Text(_isUploading ? 'Uploading...' : 'Upload CV'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Uploaded CVs List
            const Text(
              'Uploaded CVs',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _uploadedCVs.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 64,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No CVs uploaded yet',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _uploadedCVs.length,
                        itemBuilder: (context, index) {
                          final cv = _uploadedCVs[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.description),
                              title: Text(cv['filename'] ?? 'CV'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Platform: ${cv['platform'] ?? 'General'}'),
                                  if (cv['notes'] != null && cv['notes'].toString().isNotEmpty)
                                    Text('Notes: ${cv['notes']}'),
                                  Text(
                                    'Uploaded: ${cv['uploaded_at'] ?? 'Unknown'}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'download',
                                    child: Row(
                                      children: [
                                        Icon(Icons.download),
                                        SizedBox(width: 8),
                                        Text('Download'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  if (value == 'delete') {
                                    _deleteCV(cv['id'].toString());
                                  } else if (value == 'download') {
                                    FileUploadService.downloadCV(
                                      cv['id'].toString(),
                                      cv['filename'] ?? 'cv.pdf',
                                    );
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}
