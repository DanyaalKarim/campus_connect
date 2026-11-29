import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Provider that monitors internet connectivity status in real-time
/// using the connectivity_plus package.
class ConnectivityProvider extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription _subscription;

  bool _isOffline = false;
  bool _showOnlineMessage = false;
  bool _hasInitialCheck = false;
  Timer? _onlineTimer;

  bool get isOffline => _isOffline;
  bool get showOnlineMessage => _showOnlineMessage;

  ConnectivityProvider() {
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateConnectionStatus(results);
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
    }

    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
      onError: (e) {
        debugPrint('Connectivity stream error: $e');
      },
    );
  }

  void _updateConnectionStatus(dynamic results) {
    bool currentlyOffline = false;

    if (results is List<ConnectivityResult>) {
      currentlyOffline = results.isEmpty ||
          (results.length == 1 && results.first == ConnectivityResult.none);
    } else if (results is ConnectivityResult) {
      currentlyOffline = (results == ConnectivityResult.none);
    }

    // Trigger "Back online" message if transitioning from offline -> online
    if (_hasInitialCheck && _isOffline && !currentlyOffline) {
      _showOnlineMessage = true;
      _onlineTimer?.cancel();
      _onlineTimer = Timer(const Duration(seconds: 3), () {
        _showOnlineMessage = false;
        notifyListeners();
      });
    } else if (currentlyOffline) {
      _showOnlineMessage = false;
    }

    _isOffline = currentlyOffline;
    _hasInitialCheck = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    _onlineTimer?.cancel();
    super.dispose();
  }
}
