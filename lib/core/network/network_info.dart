import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_info.g.dart';

/// Network connectivity information service
class NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfo({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  /// Check if device has network connection
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  /// Get current connectivity status
  Future<List<ConnectivityResult>> get connectivityStatus async {
    return await _connectivity.checkConnectivity();
  }

  /// Stream of connectivity changes
  Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  /// Check if connected via WiFi
  Future<bool> get isConnectedViaWifi async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.wifi);
  }

  /// Check if connected via mobile data
  Future<bool> get isConnectedViaMobile async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.mobile);
  }

  /// Check if connected via ethernet
  Future<bool> get isConnectedViaEthernet async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.ethernet);
  }
}

/// Provider for NetworkInfo
@Riverpod(keepAlive: true)
NetworkInfo networkInfo(Ref ref) {
  return NetworkInfo();
}

/// Provider for current connectivity status
@riverpod
Future<bool> isConnected(Ref ref) async {
  final networkInfo = ref.watch(networkInfoProvider);
  return await networkInfo.isConnected;
}

/// Stream provider for connectivity changes
@riverpod
Stream<bool> connectivityStream(Ref ref) {
  final networkInfo = ref.watch(networkInfoProvider);
  return networkInfo.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
}
