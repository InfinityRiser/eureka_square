import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_service.g.dart';

/// Network connectivity status
enum ConnectivityStatus {
  online,
  offline,
  unknown;

  bool get isOnline => this == ConnectivityStatus.online;
  bool get isOffline => this == ConnectivityStatus.offline;
}

/// Service to monitor network connectivity
class ConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  /// Get current connectivity status
  Future<ConnectivityStatus> checkConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();

      if (results.contains(ConnectivityResult.none)) {
        return ConnectivityStatus.offline;
      }

      // Has some form of connectivity
      if (results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet)) {
        return ConnectivityStatus.online;
      }

      return ConnectivityStatus.unknown;
    } catch (e) {
      return ConnectivityStatus.unknown;
    }
  }

  /// Stream of connectivity changes
  Stream<ConnectivityStatus> get connectivityStream {
    return _connectivity.onConnectivityChanged.map((results) {
      if (results.contains(ConnectivityResult.none)) {
        return ConnectivityStatus.offline;
      }

      if (results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet)) {
        return ConnectivityStatus.online;
      }

      return ConnectivityStatus.unknown;
    });
  }
}

/// Provider for ConnectivityService
@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) {
  return ConnectivityService();
}

/// Provider for current connectivity status
@riverpod
Future<ConnectivityStatus> connectivityStatus(Ref ref) async {
  final service = ref.watch(connectivityServiceProvider);
  return service.checkConnectivity();
}

/// Provider for connectivity stream
@riverpod
Stream<ConnectivityStatus> connectivityStream(Ref ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.connectivityStream;
}
