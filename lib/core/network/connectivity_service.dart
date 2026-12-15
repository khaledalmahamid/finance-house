import 'package:connectivity_plus/connectivity_plus.dart';

/// Reads and streams the device connectivity status.
class ConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService(this._connectivity);

  Future<List<ConnectivityResult>> checkConnectivity() {
    return _connectivity.checkConnectivity();
  }

  Future<bool> get isOnline async => isConnected(await checkConnectivity());

  Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  Stream<bool> get onStatusChanged =>
      onConnectivityChanged.map(isConnected).distinct();

  bool isConnected(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
