import 'dart:async';

/// Abstracts connectivity. Currently uses in-memory flag for fake API.
/// Replace with connectivity_plus (or platform channel) when wiring real backend.
class ConnectivityService {
  ConnectivityService() {
    _controller = StreamController<bool>.broadcast();
    _controller.add(_isOnline);
  }

  bool _isOnline = true;
  late final StreamController<bool> _controller;

  bool get isOnline => _isOnline;
  Stream<bool> get onlineStream => _controller.stream;

  void setOnline(bool value) {
    if (_isOnline == value) return;
    _isOnline = value;
    _controller.add(_isOnline);
  }

  void dispose() {
    _controller.close();
  }
}
