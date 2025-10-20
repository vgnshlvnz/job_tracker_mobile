import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cv_record.dart';

class CVProvider with ChangeNotifier {
  List<CVRecord> _cvRecords = [];
  bool _isLoading = true;
  static const String _cvRecordsKey = 'cv_records';

  List<CVRecord> get cvRecords => _cvRecords;
  bool get isLoading => _isLoading;

  CVProvider() {
    _loadCVRecords();
  }

  /// Load CV records from shared preferences
  Future<void> _loadCVRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = prefs.getString(_cvRecordsKey);

      if (recordsJson != null) {
        final List<dynamic> recordsList = json.decode(recordsJson);
        _cvRecords = recordsList
            .map((json) => CVRecord.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        // Add sample data for demonstration
        _cvRecords = _getSampleData();
        await _saveCVRecords();
      }
    } catch (e) {
      debugPrint('Error loading CV records: $e');
      _cvRecords = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Save CV records to shared preferences
  Future<void> _saveCVRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = json.encode(_cvRecords.map((r) => r.toJson()).toList());
      await prefs.setString(_cvRecordsKey, recordsJson);
    } catch (e) {
      debugPrint('Error saving CV records: $e');
    }
  }

  /// Add a new CV record
  Future<void> addCVRecord(CVRecord record) async {
    _cvRecords.add(record);
    await _saveCVRecords();
    notifyListeners();
  }

  /// Update an existing CV record
  Future<void> updateCVRecord(String id, CVRecord updatedRecord) async {
    final index = _cvRecords.indexWhere((r) => r.id == id);
    if (index != -1) {
      _cvRecords[index] = updatedRecord;
      await _saveCVRecords();
      notifyListeners();
    }
  }

  /// Delete a CV record
  Future<void> deleteCVRecord(String id) async {
    _cvRecords.removeWhere((r) => r.id == id);
    await _saveCVRecords();
    notifyListeners();
  }

  /// Mark CV as modified
  Future<void> markAsModified(String id) async {
    final index = _cvRecords.indexWhere((r) => r.id == id);
    if (index != -1) {
      _cvRecords[index] = _cvRecords[index].copyWith(
        isModified: true,
        modifiedDate: DateTime.now(),
      );
      await _saveCVRecords();
      notifyListeners();
    }
  }

  /// Mark CV as sent
  Future<void> markAsSent(String id) async {
    final index = _cvRecords.indexWhere((r) => r.id == id);
    if (index != -1) {
      _cvRecords[index] = _cvRecords[index].copyWith(
        isSent: true,
        sentDate: DateTime.now(),
      );
      await _saveCVRecords();
      notifyListeners();
    }
  }

  /// Get records by platform
  List<CVRecord> getRecordsByPlatform(JobPlatform platform) {
    return _cvRecords.where((r) => r.platform == platform).toList();
  }

  /// Get sent records
  List<CVRecord> getSentRecords() {
    return _cvRecords.where((r) => r.isSent).toList();
  }

  /// Get modified but not sent records
  List<CVRecord> getModifiedNotSentRecords() {
    return _cvRecords.where((r) => r.isModified && !r.isSent).toList();
  }

  /// Get sample data for demonstration
  List<CVRecord> _getSampleData() {
    return [
      CVRecord(
        id: '1',
        platform: JobPlatform.foundit,
        applicationName: 'Senior Flutter Developer at TechCorp',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 5)),
        sentDate: DateTime.now().subtract(const Duration(days: 3)),
        nextFollowUp: 'Follow up in 3 days if no response',
        notes: 'Highlighted mobile development experience',
      ),
      CVRecord(
        id: '2',
        platform: JobPlatform.jobstreet,
        applicationName: 'Mobile Developer at StartupXYZ',
        isModified: true,
        isSent: false,
        modifiedDate: DateTime.now().subtract(const Duration(days: 1)),
        nextFollowUp: 'Review and send CV by end of week',
        notes: 'Tailored for startup environment',
      ),
      CVRecord(
        id: '3',
        platform: JobPlatform.linkedin,
        applicationName: 'Full Stack Developer at Global Inc',
        isModified: false,
        isSent: false,
        nextFollowUp: 'Modify CV to emphasize backend skills',
        notes: 'Need to add recent projects',
      ),
      CVRecord(
        id: '4',
        platform: JobPlatform.foundit,
        applicationName: 'Lead Developer at Innovation Labs',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 10)),
        sentDate: DateTime.now().subtract(const Duration(days: 7)),
        nextFollowUp: 'Waiting for response - follow up in 1 week',
        notes: 'Emphasized leadership experience',
      ),
      CVRecord(
        id: '5',
        platform: JobPlatform.jobstreet,
        applicationName: 'Software Engineer at DataSystems',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 2)),
        sentDate: DateTime.now().subtract(const Duration(days: 1)),
        nextFollowUp: 'Schedule interview if contacted',
        notes: 'Focus on data processing experience',
      ),
    ];
  }
}
