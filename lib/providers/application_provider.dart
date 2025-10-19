import 'package:flutter/material.dart';
import '../models/application.dart';
import '../services/api_service.dart';

class ApplicationProvider with ChangeNotifier {
  List<Application> _applications = [];
  bool _isLoading = false;
  String? _error;
  String? _statusFilter;

  List<Application> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get statusFilter => _statusFilter;

  /// Fetch all applications from backend
  Future<void> fetchApplications({String? status}) async {
    if (_isLoading) return; // Prevent concurrent fetches

    _isLoading = true;
    _error = null;
    _statusFilter = status;

    try {
      _applications = await ApiService.getApplications(status: status);
    } catch (e) {
      _error = e.toString();
      _applications = []; // Clear on error
    } finally {
      _isLoading = false;
      notifyListeners(); // Single notification
    }
  }

  /// Refresh applications (for pull-to-refresh)
  Future<void> refreshApplications() async {
    await fetchApplications(status: _statusFilter);
  }

  /// Get single application by ID
  Future<Application?> getApplication(int id) async {
    try {
      return await ApiService.getApplication(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Fetch single application by ID (alias for getApplication)
  Future<Application?> fetchApplicationById(int id) async {
    return await getApplication(id);
  }

  /// Create new application
  Future<int?> createApplication(Application application) async {
    try {
      final id = await ApiService.createApplication(application);
      await refreshApplications();
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Update existing application
  Future<bool> updateApplication(int id, Application application) async {
    try {
      await ApiService.updateApplication(id, application);
      await refreshApplications();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete application
  Future<bool> deleteApplication(int id) async {
    try {
      await ApiService.deleteApplication(id);
      _applications.removeWhere((app) => app.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update application status
  Future<bool> updateApplicationStatus(int id, String newStatus) async {
    try {
      await ApiService.updateApplicationStatus(id, newStatus);

      // Optimistic update - update local state immediately
      final index = _applications.indexWhere((app) => app.id == id);
      if (index != -1) {
        _applications[index] = _applications[index].copyWith(status: newStatus);
      }

      notifyListeners(); // Single notification
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners(); // Notification on error for UI feedback
      return false;
    }
  }

  /// Filter applications by status locally
  List<Application> filterByStatus(String status) {
    return _applications.where((app) => app.status == status).toList();
  }

  /// Get applications count by status
  Map<String, int> getStatusCounts() {
    final counts = <String, int>{};
    for (var app in _applications) {
      counts[app.status] = (counts[app.status] ?? 0) + 1;
    }
    return counts;
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
