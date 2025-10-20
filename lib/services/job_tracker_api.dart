import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class JobTrackerApi {
  // Use 10.0.2.2 for Android emulator to access host machine's localhost
  // Use localhost or actual IP for real devices
  static const String baseUrl = 'http://10.0.2.2:5000';

  /// Fetch all applications
  static Future<List<Map<String, dynamic>>> fetchApplications() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/applications'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      } else {
        debugPrint('Failed to fetch applications: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching applications: $e');
      return [];
    }
  }

  /// Fetch a single application by ID
  static Future<Map<String, dynamic>?> fetchApplication(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/applications/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to fetch application: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching application: $e');
      return null;
    }
  }

  /// Create a new application
  static Future<Map<String, dynamic>?> createApplication(
      Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/applications'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to create application: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error creating application: $e');
      return null;
    }
  }

  /// Update an existing application
  static Future<Map<String, dynamic>?> updateApplication(
      int id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/applications/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to update application: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error updating application: $e');
      return null;
    }
  }

  /// Delete an application
  static Future<bool> deleteApplication(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/applications/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting application: $e');
      return false;
    }
  }

  /// Update application status
  static Future<bool> updateApplicationStatus(int id, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/applications/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': status}),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error updating application status: $e');
      return false;
    }
  }

  /// Fetch all notifications
  static Future<List<Map<String, dynamic>>> fetchNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/notifications'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      } else {
        debugPrint('Failed to fetch notifications: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
      return [];
    }
  }

  /// Dismiss a notification
  static Future<bool> dismissNotification(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/notifications/$id/dismiss'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error dismissing notification: $e');
      return false;
    }
  }

  /// Test API connection
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('API connection test failed: $e');
      return false;
    }
  }
}
