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
        applicationName: 'Senior Flutter Developer at Grab Holdings',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 8)),
        sentDate: DateTime.now().subtract(const Duration(days: 5)),
        nextFollowUp: 'Follow up on Dec 28 if no response received',
        notes: 'Emphasized 5+ years mobile development, highlighted GrabPay integration projects, added Flutter & Dart certifications',
      ),
      CVRecord(
        id: '2',
        platform: JobPlatform.jobstreet,
        applicationName: 'Mobile Application Developer at Petronas Digital',
        isModified: true,
        isSent: false,
        modifiedDate: DateTime.now().subtract(const Duration(days: 2)),
        nextFollowUp: 'Complete modifications and submit by Dec 25',
        notes: 'Adding oil & gas domain knowledge section, highlighting IoT sensor integration experience from previous role',
      ),
      CVRecord(
        id: '3',
        platform: JobPlatform.linkedin,
        applicationName: 'Full Stack Developer (React/Node.js) at Shopee Malaysia',
        isModified: false,
        isSent: false,
        nextFollowUp: 'Tailor CV for e-commerce focus, add microservices architecture examples',
        notes: 'Need to emphasize backend Node.js experience, add AWS deployment projects, include payment gateway integration work',
      ),
      CVRecord(
        id: '4',
        platform: JobPlatform.foundit,
        applicationName: 'Tech Lead (Mobile) at Maybank',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 12)),
        sentDate: DateTime.now().subtract(const Duration(days: 9)),
        nextFollowUp: 'Expected response by Jan 5 - follow up if not contacted',
        notes: 'Highlighted team leadership (8 developers), emphasized fintech security practices, added MAE app architecture achievements',
      ),
      CVRecord(
        id: '5',
        platform: JobPlatform.jobstreet,
        applicationName: 'Software Engineer (Flutter) at AirAsia Digital',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 3)),
        sentDate: DateTime.now().subtract(const Duration(days: 1)),
        nextFollowUp: 'Submitted Dec 22 - monitor for HR contact within 2 weeks',
        notes: 'Customized for travel tech industry, emphasized real-time booking systems, added offline-first app architecture experience',
      ),
      CVRecord(
        id: '6',
        platform: JobPlatform.linkedin,
        applicationName: 'Senior Mobile Engineer at Carsome',
        isModified: true,
        isSent: true,
        modifiedDate: DateTime.now().subtract(const Duration(days: 6)),
        sentDate: DateTime.now().subtract(const Duration(days: 4)),
        nextFollowUp: 'Applied Dec 19 - recruiter typically responds in 5-7 days',
        notes: 'Added automotive tech keywords, highlighted image processing & ML integration for car inspection features',
      ),
      CVRecord(
        id: '7',
        platform: JobPlatform.foundit,
        applicationName: 'Flutter Developer at Axiata Digital Labs',
        isModified: true,
        isSent: false,
        modifiedDate: DateTime.now().subtract(const Duration(hours: 6)),
        nextFollowUp: 'Final review tonight, submit tomorrow morning Dec 24',
        notes: 'Tailoring for telco domain - adding analytics dashboard experience, BLE integration for IoT devices',
      ),
      CVRecord(
        id: '8',
        platform: JobPlatform.jobstreet,
        applicationName: 'Mobile Developer (iOS/Android) at CIMB Bank',
        isModified: false,
        isSent: false,
        nextFollowUp: 'Research CIMB Clicks app features, modify CV to match their tech stack (Swift/Kotlin)',
        notes: 'Requires native development emphasis - currently focused on Flutter, need to highlight native iOS/Android experience',
      ),
    ];
  }
}
