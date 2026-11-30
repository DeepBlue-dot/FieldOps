import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService() : _connectivity = Connectivity();

  final Connectivity _connectivity;
  final _statusController = StreamController<bool>.broadcast();

  Stream<bool> get onConnectivityChanged => _statusController.stream;

  late StreamSubscription<List<ConnectivityResult>> _sub;

  void initialize() {
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final isConnected = results.any((r) => r != ConnectivityResult.none);
      _statusController.add(isConnected);
    });
  }

  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  void dispose() {
    _sub.cancel();
    _statusController.close();
  }
}
