import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Future<void> checkConnection();
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  @override
  Future<void> checkConnection() async {
    final connected = await isConnected;
    if (!connected) {
      throw const NetworkException(
        message: 'No internet connection. Please check your network settings.',
      );
    }
  }
}
