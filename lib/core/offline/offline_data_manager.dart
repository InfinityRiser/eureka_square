import 'package:flutter/foundation.dart';

/// Offline-first data layer manager
/// Handles caching, syncing, and offline data access
class OfflineDataManager {
  static final OfflineDataManager _instance = OfflineDataManager._internal();
  factory OfflineDataManager() => _instance;
  OfflineDataManager._internal();

  // In-memory cache for quick access
  final Map<String, CachedData> _cache = {};

  // Pending sync queue
  final List<PendingOperation> _syncQueue = [];

  bool _isOnline = true;
  bool _isSyncing = false;

  /// Initialize the offline manager
  Future<void> initialize() async {
    debugPrint('📦 Initializing Offline Data Manager');

    // Load cached data from local storage
    await _loadCache();

    // Set up network listener
    _setupNetworkListener();

    debugPrint('✅ Offline Data Manager initialized');
  }

  /// Get data with offline-first strategy
  Future<T?> getData<T>({
    required String key,
    required Future<T> Function() fetchFromNetwork,
    Duration cacheDuration = const Duration(hours: 24),
  }) async {
    // 1. Try cache first (offline-first)
    final cached = _getFromCache<T>(key);
    if (cached != null && !cached.isExpired(cacheDuration)) {
      debugPrint('📦 Cache HIT: $key');
      return cached.data;
    }

    // 2. If online, fetch from network
    if (_isOnline) {
      try {
        debugPrint('🌐 Fetching from network: $key');
        final data = await fetchFromNetwork();

        // Cache the result
        _saveToCache(key, data);

        return data;
      } catch (e) {
        debugPrint('❌ Network fetch failed: $e');

        // Fallback to stale cache if available
        if (cached != null) {
          debugPrint('📦 Using stale cache: $key');
          return cached.data;
        }

        rethrow;
      }
    }

    // 3. Offline mode - use cache
    if (cached != null) {
      debugPrint('📦 Offline mode - using cache: $key');
      return cached.data;
    }

    throw OfflineException('No cached data available for $key');
  }

  /// Save data with automatic sync when online
  Future<void> saveData({
    required String key,
    required dynamic data,
    required Future<void> Function() syncToNetwork,
  }) async {
    // 1. Save to local cache immediately
    _saveToCache(key, data);
    debugPrint('💾 Saved to cache: $key');

    // 2. If online, sync to network
    if (_isOnline) {
      try {
        await syncToNetwork();
        debugPrint('✅ Synced to network: $key');
      } catch (e) {
        debugPrint('❌ Sync failed, queued for later: $e');
        _queueForSync(key, syncToNetwork);
      }
    } else {
      // Queue for sync when online
      debugPrint('📤 Queued for sync: $key');
      _queueForSync(key, syncToNetwork);
    }
  }

  /// Delete data
  Future<void> deleteData({
    required String key,
    required Future<void> Function() deleteFromNetwork,
  }) async {
    // Remove from cache
    _cache.remove(key);

    // If online, delete from network
    if (_isOnline) {
      try {
        await deleteFromNetwork();
      } catch (e) {
        debugPrint('❌ Network delete failed: $e');
        // Queue delete operation
        _queueForSync(key, deleteFromNetwork);
      }
    } else {
      // Queue for deletion when online
      _queueForSync(key, deleteFromNetwork);
    }
  }

  /// Sync all pending operations
  Future<void> syncPendingOperations() async {
    if (!_isOnline || _isSyncing) return;

    _isSyncing = true;
    debugPrint('🔄 Syncing ${_syncQueue.length} pending operations');

    final failures = <PendingOperation>[];

    for (final operation in List.from(_syncQueue)) {
      try {
        await operation.execute();
        _syncQueue.remove(operation);
        debugPrint('✅ Synced: ${operation.key}');
      } catch (e) {
        debugPrint('❌ Sync failed: ${operation.key} - $e');
        failures.add(operation);
      }
    }

    _syncQueue.clear();
    _syncQueue.addAll(failures);

    _isSyncing = false;
    debugPrint('✅ Sync complete. ${_syncQueue.length} operations remaining');
  }

  /// Clear all cached data
  Future<void> clearCache() async {
    _cache.clear();
    debugPrint('🗑️ Cache cleared');
  }

  /// Clear expired cache entries
  void clearExpiredCache(Duration maxAge) {
    _cache.removeWhere((key, value) => value.isExpired(maxAge));
    debugPrint('🗑️ Expired cache cleared');
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'total_entries': _cache.length,
      'pending_sync': _syncQueue.length,
      'is_online': _isOnline,
      'is_syncing': _isSyncing,
    };
  }

  // Private methods

  CachedData<T>? _getFromCache<T>(String key) {
    final cached = _cache[key];
    if (cached != null && cached.data is T) {
      return cached as CachedData<T>;
    }
    return null;
  }

  void _saveToCache(String key, dynamic data) {
    _cache[key] = CachedData(data: data, timestamp: DateTime.now());
  }

  void _queueForSync(String key, Future<void> Function() operation) {
    _syncQueue.add(PendingOperation(key: key, execute: operation, timestamp: DateTime.now()));
  }

  Future<void> _loadCache() async {
    // TODO: Load from persistent storage (Drift/Hive)
    debugPrint('📥 Loading cache from storage');
  }

  void _setupNetworkListener() {
    // TODO: Implement actual network listener
    // Use connectivity_plus package
    debugPrint('📡 Network listener setup');
  }

  /// Set online status (for testing or manual control)
  void setOnlineStatus(bool isOnline) {
    final wasOffline = !_isOnline;
    _isOnline = isOnline;

    if (wasOffline && isOnline) {
      debugPrint('🌐 Back online - syncing pending operations');
      syncPendingOperations();
    }
  }
}

/// Cached data with timestamp
class CachedData<T> {
  final T data;
  final DateTime timestamp;

  CachedData({required this.data, required this.timestamp});

  bool isExpired(Duration maxAge) {
    return DateTime.now().difference(timestamp) > maxAge;
  }

  Duration get age => DateTime.now().difference(timestamp);
}

/// Pending operation for sync queue
class PendingOperation {
  final String key;
  final Future<void> Function() execute;
  final DateTime timestamp;

  PendingOperation({required this.key, required this.execute, required this.timestamp});
}

/// Exception thrown when offline and no cache available
class OfflineException implements Exception {
  final String message;
  OfflineException(this.message);

  @override
  String toString() => 'OfflineException: $message';
}

/// Extension for easy offline-first operations
extension OfflineFirstFuture<T> on Future<T> {
  /// Wrap future with offline-first caching
  Future<T> withOfflineCache({
    required String cacheKey,
    Duration cacheDuration = const Duration(hours: 24),
  }) async {
    return await OfflineDataManager().getData<T>(
          key: cacheKey,
          fetchFromNetwork: () => this,
          cacheDuration: cacheDuration,
        ) ??
        await this;
  }
}

/// Usage Example:
/// 
/// ```dart
/// // Get data with offline-first
/// final user = await OfflineDataManager().getData<User>(
///   key: 'user_123',
///   fetchFromNetwork: () => apiClient.getUser('123'),
///   cacheDuration: Duration(hours: 1),
/// );
/// 
/// // Save data with auto-sync
/// await OfflineDataManager().saveData(
///   key: 'user_123',
///   data: updatedUser,
///   syncToNetwork: () => apiClient.updateUser(updatedUser),
/// );
/// 
/// // Or use extension
/// final posts = await apiClient.getPosts().withOfflineCache(
///   cacheKey: 'posts_feed',
///   cacheDuration: Duration(minutes: 30),
/// );
/// ```
