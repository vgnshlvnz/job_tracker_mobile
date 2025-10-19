import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/application.dart';
import '../models/notification.dart';
import 'connectivity_service.dart';

class ApiService {
  // IMPORTANT: Update this to match your Flask backend IP address
  // For emulator: use 10.0.2.2
  // For physical device on same network: use your computer's local IP
  static const String baseUrl = 'http://192.168.88.253:5000/api';

  // HTTP client with timeout
  static final _client = http.Client();
  static const Duration _timeout = Duration(seconds: 30);

  // Connectivity service
  static final _connectivityService = ConnectivityService();

  // Response caching
  static final Map<String, _CacheEntry> _cache = {};
  static const Duration _defaultCacheDuration = Duration(minutes: 5);

  // Check internet connectivity before making requests
  static Future<void> _checkConnectivity() async {
    final isConnected = await _connectivityService.isConnected;
    if (!isConnected) {
      throw NoInternetException();
    }
  }

  // Clear cache (call on app pause/low memory)
  static void clearCache() {
    _cache.clear();
  }

  // Invalidate specific cache entries
  static void invalidateCache([String? pattern]) {
    if (pattern == null) {
      _cache.clear();
    } else {
      _cache.removeWhere((key, _) => key.startsWith(pattern));
    }
  }

  // Helper for cached requests
  static Future<T> _cachedRequest<T>(
    String cacheKey,
    Future<T> Function() request, {
    Duration? cacheDuration,
  }) async {
    // Check cache
    if (_cache.containsKey(cacheKey)) {
      final entry = _cache[cacheKey]!;
      final maxAge = cacheDuration ?? _defaultCacheDuration;

      if (DateTime.now().difference(entry.timestamp) < maxAge) {
        return entry.data as T;
      }
    }

    // Fetch fresh data
    final data = await request();

    // Cache response
    _cache[cacheKey] = _CacheEntry(data: data, timestamp: DateTime.now());

    return data;
  }

  // Helper method to handle HTTP responses
  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return json.decode(response.body);
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: _extractErrorMessage(response),
      );
    }
  }

  static String _extractErrorMessage(http.Response response) {
    try {
      final data = json.decode(response.body);
      return data['error'] ?? data['message'] ?? 'Unknown error';
    } catch (e) {
      return 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
    }
  }

  // ========================================================================
  // APPLICATIONS API
  // ========================================================================

  /// Get all applications with optional status filter
  static Future<List<Application>> getApplications({String? status}) async {
    await _checkConnectivity();
    final cacheKey = 'applications_${status ?? 'all'}';

    return _cachedRequest<List<Application>>(
      cacheKey,
      () async {
        try {
          final uri = status != null
              ? Uri.parse('$baseUrl/applications?status=$status')
              : Uri.parse('$baseUrl/applications');

          final response = await _client.get(uri).timeout(_timeout);
          final data = _handleResponse(response) as List;

          return data.map((json) => Application.fromJson(json)).toList();
        } catch (e) {
          throw _handleError(e);
        }
      },
      cacheDuration: const Duration(minutes: 5),
    );
  }

  /// Get single application by ID
  static Future<Application> getApplication(int id) async {
    await _checkConnectivity();
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/applications/$id'))
          .timeout(_timeout);

      final data = _handleResponse(response);
      return Application.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Create new application
  static Future<int> createApplication(Application application) async {
    await _checkConnectivity();
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/applications'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(application.toJson()),
          )
          .timeout(_timeout);

      final data = _handleResponse(response);

      // Invalidate applications and dashboard cache
      invalidateCache('applications');
      invalidateCache('dashboard');

      return data['id'] as int;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update existing application
  static Future<void> updateApplication(int id, Application application) async {
    await _checkConnectivity();
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl/applications/$id'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(application.toJson()),
          )
          .timeout(_timeout);

      _handleResponse(response);

      // Invalidate applications and dashboard cache
      invalidateCache('applications');
      invalidateCache('dashboard');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete application
  static Future<void> deleteApplication(int id) async {
    await _checkConnectivity();
    try {
      final response = await _client
          .delete(Uri.parse('$baseUrl/applications/$id'))
          .timeout(_timeout);

      _handleResponse(response);

      // Invalidate applications and dashboard cache
      invalidateCache('applications');
      invalidateCache('dashboard');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Update application status
  static Future<Map<String, dynamic>> updateApplicationStatus(
    int id,
    String newStatus,
  ) async {
    await _checkConnectivity();
    try {
      final response = await _client
          .put(
            Uri.parse('$baseUrl/applications/$id/status'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'status': newStatus}),
          )
          .timeout(_timeout);

      return _handleResponse(response) as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========================================================================
  // NOTIFICATIONS API
  // ========================================================================

  /// Get notifications with optional filters
  /// [tab] can be: 'upcoming', 'expired', 'removed'
  /// [days] filter for upcoming notifications (3, 5, 7, etc.)
  static Future<List<JobNotification>> getNotifications({
    String tab = 'upcoming',
    int? days,
  }) async {
    await _checkConnectivity();
    try {
      final queryParams = <String, String>{'tab': tab};
      if (days != null) {
        queryParams['days'] = days.toString();
      }

      final uri = Uri.parse('$baseUrl/notifications')
          .replace(queryParameters: queryParams);

      final response = await _client.get(uri).timeout(_timeout);
      final data = _handleResponse(response) as List;

      return data.map((json) => JobNotification.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get single notification by ID
  static Future<JobNotification> getNotification(int id) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/notifications/$id'))
          .timeout(_timeout);

      final data = _handleResponse(response);
      return JobNotification.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Dismiss a notification
  static Future<void> dismissNotification(int id, {String? reason}) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/notifications/$id/dismiss'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'reason': reason ?? 'User dismissed'}),
          )
          .timeout(_timeout);

      _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Snooze a notification for X days
  static Future<void> snoozeNotification(int id, int days) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/notifications/$id/snooze'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'days': days}),
          )
          .timeout(_timeout);

      _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Mark notification as done
  static Future<void> markNotificationDone(int id) async {
    try {
      final response = await _client
          .post(Uri.parse('$baseUrl/notifications/$id/mark-done'))
          .timeout(_timeout);

      _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get notification counts for all tabs
  static Future<NotificationCounts> getNotificationCounts() async {
    await _checkConnectivity();
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/notifications/counts'))
          .timeout(_timeout);

      final data = _handleResponse(response);
      return NotificationCounts.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========================================================================
  // DASHBOARD API
  // ========================================================================

  /// Get dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats() async {
    await _checkConnectivity();
    return _cachedRequest<Map<String, dynamic>>(
      'dashboard_stats',
      () async {
        try {
          final response = await _client
              .get(Uri.parse('$baseUrl/dashboard/stats'))
              .timeout(_timeout);

          return _handleResponse(response) as Map<String, dynamic>;
        } catch (e) {
          throw _handleError(e);
        }
      },
      cacheDuration: const Duration(minutes: 10), // Dashboard can be cached longer
    );
  }

  // ========================================================================
  // CONFIGURATION API
  // ========================================================================

  /// Get all available statuses from backend config
  static Future<List<dynamic>> getStatuses() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/config/statuses'))
          .timeout(_timeout);

      return _handleResponse(response) as List;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all pipeline stages from backend config
  static Future<List<dynamic>> getStages() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/config/stages'))
          .timeout(_timeout);

      return _handleResponse(response) as List;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========================================================================
  // PROSPECTIVE APPLICATIONS API
  // ========================================================================

  /// Get all prospective applications
  static Future<List<dynamic>> getProspectiveApplications() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/prospective'))
          .timeout(_timeout);

      return _handleResponse(response) as List;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Convert prospective application to submitted application
  static Future<int> convertProspective(int id) async {
    try {
      final response = await _client
          .post(Uri.parse('$baseUrl/prospective/$id/convert'))
          .timeout(_timeout);

      final data = _handleResponse(response);
      return data['application_id'] as int;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========================================================================
  // ERROR HANDLING
  // ========================================================================

  static Exception _handleError(dynamic error) {
    if (error is NoInternetException) {
      return error;
    } else if (error is ApiException) {
      return error;
    } else if (error is SocketException) {
      return NoInternetException(
        message: 'Unable to connect to server. Please check your internet connection.',
      );
    } else if (error is http.ClientException) {
      return NoInternetException(
        message: 'Network error. Please check your internet connection and try again.',
      );
    } else if (error is TimeoutException) {
      return ApiException(
        statusCode: 0,
        message: 'Request timed out. Please check your connection and try again.',
      );
    } else {
      return ApiException(
        statusCode: 0,
        message: error.toString(),
      );
    }
  }

  // ========================================================================
  // HEALTH CHECK
  // ========================================================================

  /// Test connection to backend
  static Future<bool> testConnection() async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/config/statuses'))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

// Custom exception for API errors
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}

// Custom exception for no internet connectivity
class NoInternetException implements Exception {
  final String message;

  NoInternetException({
    this.message = 'No internet connection. Please check your network settings and try again.',
  });

  @override
  String toString() => message;
}

// Cache entry for API responses
class _CacheEntry {
  final dynamic data;
  final DateTime timestamp;

  _CacheEntry({required this.data, required this.timestamp});
}
