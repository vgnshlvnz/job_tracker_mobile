import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  List<JobNotification> _notifications = [];
  NotificationCounts? _counts;
  bool _isLoading = false;
  String? _error;
  String _currentTab = 'upcoming';
  int? _daysFilter;

  List<JobNotification> get notifications => _notifications;
  NotificationCounts? get counts => _counts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentTab => _currentTab;
  int? get daysFilter => _daysFilter;

  /// Fetch notifications for a specific tab
  Future<void> fetchNotifications({
    String tab = 'upcoming',
    int? days,
  }) async {
    if (_isLoading) return; // Prevent concurrent fetches

    _isLoading = true;
    _error = null;
    _currentTab = tab;
    _daysFilter = days;

    try {
      _notifications = await ApiService.getNotifications(tab: tab, days: days);
    } catch (e) {
      _error = e.toString();
      _notifications = []; // Clear on error
    } finally {
      _isLoading = false;
      notifyListeners(); // Single notification
    }
  }

  /// Refresh current notifications
  Future<void> refreshNotifications() async {
    await fetchNotifications(tab: _currentTab, days: _daysFilter);
  }

  /// Fetch notification counts
  Future<void> fetchCounts() async {
    try {
      _counts = await ApiService.getNotificationCounts();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Get single notification by ID
  Future<JobNotification?> getNotification(int id) async {
    try {
      return await ApiService.getNotification(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Dismiss a notification
  Future<bool> dismissNotification(int id, {String? reason}) async {
    try {
      await ApiService.dismissNotification(id, reason: reason);

      // Remove from local list
      _notifications.removeWhere((notif) => notif.id == id);

      // Refresh counts
      await fetchCounts();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Snooze a notification
  Future<bool> snoozeNotification(int id, int days) async {
    try {
      await ApiService.snoozeNotification(id, days);

      // Remove from local list (it will appear again after refresh)
      _notifications.removeWhere((notif) => notif.id == id);

      // Refresh counts
      await fetchCounts();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Mark notification as done
  Future<bool> markNotificationDone(int id) async {
    try {
      await ApiService.markNotificationDone(id);

      // Remove from local list
      _notifications.removeWhere((notif) => notif.id == id);

      // Refresh counts
      await fetchCounts();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Filter notifications by priority locally
  List<JobNotification> filterByPriority(String priority) {
    return _notifications.where((notif) => notif.priority == priority).toList();
  }

  /// Get notifications grouped by date
  Map<String, List<JobNotification>> getNotificationsByDate() {
    final grouped = <String, List<JobNotification>>{};

    for (var notif in _notifications) {
      final date = notif.scheduledDate.split(' ')[0]; // Get date part only
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(notif);
    }

    return grouped;
  }

  /// Get overdue notifications count
  int get overdueCount {
    return _notifications.where((notif) => notif.isOverdue()).length;
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Set current tab without fetching
  void setCurrentTab(String tab) {
    _currentTab = tab;
    notifyListeners();
  }

  /// Set days filter without fetching
  void setDaysFilter(int? days) {
    _daysFilter = days;
    notifyListeners();
  }
}
