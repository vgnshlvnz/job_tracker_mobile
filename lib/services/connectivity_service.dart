import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to check and monitor network connectivity status
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  List<ConnectivityResult> _currentStatus = [ConnectivityResult.none];
  final _controller = StreamController<bool>.broadcast();

  /// Stream of connectivity status (true = connected, false = disconnected)
  Stream<bool> get onConnectivityChanged => _controller.stream;

  /// Get current connectivity status
  List<ConnectivityResult> get currentStatus => _currentStatus;

  /// Check if device is currently connected to internet
  Future<bool> get isConnected async {
    try {
      final result = await _connectivity.checkConnectivity();
      _currentStatus = result;
      return !result.contains(ConnectivityResult.none);
    } catch (e) {
      return false;
    }
  }

  /// Get a user-friendly connectivity status message
  String getConnectivityMessage() {
    if (_currentStatus.contains(ConnectivityResult.none)) {
      return 'No internet connection';
    } else if (_currentStatus.contains(ConnectivityResult.mobile)) {
      return 'Connected via mobile data';
    } else if (_currentStatus.contains(ConnectivityResult.wifi)) {
      return 'Connected via WiFi';
    } else if (_currentStatus.contains(ConnectivityResult.ethernet)) {
      return 'Connected via Ethernet';
    } else {
      return 'Connected';
    }
  }

  /// Start monitoring connectivity changes
  void startMonitoring() {
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _currentStatus = result;
      final isConnected = !result.contains(ConnectivityResult.none);
      _controller.add(isConnected);
    });
  }

  /// Stop monitoring connectivity changes
  void stopMonitoring() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Dispose of resources
  void dispose() {
    stopMonitoring();
    _controller.close();
  }
}
