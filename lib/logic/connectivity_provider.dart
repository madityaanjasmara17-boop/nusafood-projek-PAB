import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// A state provider that monitors real-time device network connectivity.
///
/// Implements the internet connection check requirement using
/// `connectivity_plus` while gracefully falling back in headless test
/// environments where platform channels are unavailable.
class ConnectivityProvider extends ChangeNotifier {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isConnected = true;
  bool _isChecking = false;
  List<ConnectivityResult> _results = const [ConnectivityResult.wifi];
  DateTime? _lastCheckedAt;

  /// Creates a [ConnectivityProvider] and optionally starts listening for changes.
  ConnectivityProvider({
    Connectivity? connectivity,
    bool autoInit = true,
  }) : _connectivity = connectivity ?? Connectivity() {
    if (autoInit) {
      _initConnectivity();
    }
  }

  /// Whether this device currently has an active network connection.
  bool get isConnected => _isConnected;

  /// Whether a manual connectivity check is currently running.
  bool get isChecking => _isChecking;

  /// The latest list of active [ConnectivityResult] transports.
  List<ConnectivityResult> get results => List.unmodifiable(_results);

  /// The timestamp of the most recent connectivity check.
  DateTime? get lastCheckedAt => _lastCheckedAt;

  /// A human-readable Indonesian label describing the active connection type.
  String get connectionTypeLabel {
    if (!_isConnected || _results.isEmpty) {
      return 'Tidak Terhubung (Mode Offline)';
    }
    if (_results.contains(ConnectivityResult.wifi)) {
      return 'Terhubung via Wi-Fi';
    }
    if (_results.contains(ConnectivityResult.mobile)) {
      return 'Terhubung via Data Seluler';
    }
    if (_results.contains(ConnectivityResult.ethernet)) {
      return 'Terhubung via Ethernet';
    }
    if (_results.contains(ConnectivityResult.vpn)) {
      return 'Terhubung via VPN';
    }
    return 'Terhubung ke Internet';
  }

  Future<void> _initConnectivity() async {
    await checkConnection();
    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        _updateStatus,
        onError: (_) {},
      );
    } catch (_) {
      // Platform channel may be unavailable in headless widget tests.
    }
  }

  /// Performs an on-demand connectivity check and updates listeners.
  Future<void> checkConnection() async {
    _isChecking = true;
    notifyListeners();

    try {
      final status = await _connectivity.checkConnectivity();
      _updateStatus(status);
    } catch (_) {
      // Keep default offline-safe state in non-plugin environments.
      _lastCheckedAt = DateTime.now();
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }

  void _updateStatus(List<ConnectivityResult> results) {
    _results = results;
    _isConnected = results.any((r) => r != ConnectivityResult.none);
    _lastCheckedAt = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
