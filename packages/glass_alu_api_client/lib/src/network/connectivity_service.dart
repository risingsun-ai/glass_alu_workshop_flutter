import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Reactive connectivity monitor wrapping `connectivity_plus` so interceptors,
/// UI status banners, and [SyncEngine] know immediately when the device goes
/// offline or regains Wi-Fi / Cellular / Ethernet connectivity.
class ConnectivityService {
  final Connectivity _connectivity;
  final StreamController<bool> _onlineController = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  ConnectivityService([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  bool get isOnline => _isOnline;
  Stream<bool> get onStatusChanged => _onlineController.stream;

  Future<void> init() async {
    final initial = await _connectivity.checkConnectivity();
    _isOnline = _hasNetwork(initial);
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = _hasNetwork(results);
      if (online != _isOnline) {
        _isOnline = online;
        _onlineController.add(online);
      }
    });
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Allows manual override during integration tests or airplane-mode simulation.
  void setSimulatedOnline(bool online) {
    if (online != _isOnline) {
      _isOnline = online;
      _onlineController.add(online);
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _onlineController.close();
  }
}
