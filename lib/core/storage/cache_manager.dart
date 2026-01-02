import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'cache_manager.g.dart';

/// Cache policy for different data types
enum CachePolicy {
  /// Return cache first, then fetch from network
  cacheFirst,

  /// Fetch from network first, fallback to cache
  networkFirst,

  /// Only return cached data
  cacheOnly,

  /// Only fetch from network (no caching)
  networkOnly,

  /// Return stale cache while fetching fresh data
  staleWhileRevalidate,
}

/// Cache entry with expiration
class CacheEntry<T> {
  final T data;
  final DateTime timestamp;
  final Duration ttl;

  CacheEntry({
    required this.data,
    required this.timestamp,
    required this.ttl,
  });

  bool get isExpired => DateTime.now().isAfter(timestamp.add(ttl));

  Map<String, dynamic> toJson(Object Function(T) toJsonT) => {
        'data': toJsonT(data),
        'timestamp': timestamp.millisecondsSinceEpoch,
        'ttl': ttl.inMilliseconds,
      };

  factory CacheEntry.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) {
    return CacheEntry(
      data: fromJsonT(json['data']),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      ttl: Duration(milliseconds: json['ttl'] as int),
    );
  }
}

/// Cache manager for API responses and data
class CacheManager {
  final SharedPreferences _prefs;
  final Map<String, CacheEntry<dynamic>> _memoryCache = {};

  static const String _cachePrefix = 'cache_';
  static const int _maxMemoryCacheSize = 100;
  static const Duration defaultTtl = Duration(hours: 1);

  CacheManager(this._prefs);

  /// Get cached data with specified policy
  Future<T?> get<T>({
    required String key,
    required Future<T> Function() fetcher,
    required T Function(Map<String, dynamic>) fromJson,
    required Map<String, dynamic> Function(T) toJson,
    CachePolicy policy = CachePolicy.cacheFirst,
    Duration? ttl,
  }) async {
    switch (policy) {
      case CachePolicy.cacheFirst:
        return _cacheFirst(key, fetcher, fromJson, toJson, ttl);
      case CachePolicy.networkFirst:
        return _networkFirst(key, fetcher, fromJson, toJson, ttl);
      case CachePolicy.cacheOnly:
        return _cacheOnly(key, fromJson);
      case CachePolicy.networkOnly:
        return _networkOnly(key, fetcher, toJson, ttl);
      case CachePolicy.staleWhileRevalidate:
        return _staleWhileRevalidate(key, fetcher, fromJson, toJson, ttl);
    }
  }

  Future<T?> _cacheFirst<T>(
    String key,
    Future<T> Function() fetcher,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
    Duration? ttl,
  ) async {
    // Check memory cache
    final memoryEntry = _memoryCache[key];
    if (memoryEntry != null && !memoryEntry.isExpired) {
      return memoryEntry.data as T;
    }

    // Check disk cache
    final diskEntry = _getDiskCache<T>(key, fromJson);
    if (diskEntry != null && !diskEntry.isExpired) {
      _memoryCache[key] = diskEntry;
      return diskEntry.data;
    }

    // Fetch from network
    try {
      final data = await fetcher();
      await _setCache(key, data, toJson, ttl ?? defaultTtl);
      return data;
    } catch (e) {
      // Return stale cache if available
      if (diskEntry != null) {
        return diskEntry.data;
      }
      rethrow;
    }
  }

  Future<T?> _networkFirst<T>(
    String key,
    Future<T> Function() fetcher,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
    Duration? ttl,
  ) async {
    try {
      final data = await fetcher();
      await _setCache(key, data, toJson, ttl ?? defaultTtl);
      return data;
    } catch (e) {
      final cachedEntry = _getDiskCache<T>(key, fromJson);
      if (cachedEntry != null) {
        return cachedEntry.data;
      }
      rethrow;
    }
  }

  Future<T?> _cacheOnly<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final entry = _memoryCache[key] ?? _getDiskCache<T>(key, fromJson);
    return entry?.data as T?;
  }

  Future<T?> _networkOnly<T>(
    String key,
    Future<T> Function() fetcher,
    Map<String, dynamic> Function(T) toJson,
    Duration? ttl,
  ) async {
    final data = await fetcher();
    await _setCache(key, data, toJson, ttl ?? defaultTtl);
    return data;
  }

  Future<T?> _staleWhileRevalidate<T>(
    String key,
    Future<T> Function() fetcher,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
    Duration? ttl,
  ) async {
    final cached = _memoryCache[key] ?? _getDiskCache<T>(key, fromJson);

    // Fetch in background
    fetcher().then((data) {
      _setCache(key, data, toJson, ttl ?? defaultTtl);
    }).catchError((_) {});

    return cached?.data as T?;
  }

  Future<void> _setCache<T>(
    String key,
    T data,
    Map<String, dynamic> Function(T) toJson,
    Duration ttl,
  ) async {
    final entry = CacheEntry<T>(
      data: data,
      timestamp: DateTime.now(),
      ttl: ttl,
    );

    // Memory cache with size limit
    if (_memoryCache.length >= _maxMemoryCacheSize) {
      _evictOldestMemoryCache();
    }
    _memoryCache[key] = entry;

    // Disk cache
    final json = entry.toJson((d) => toJson(d));
    await _prefs.setString('$_cachePrefix$key', jsonEncode(json));
  }

  CacheEntry<T>? _getDiskCache<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final jsonStr = _prefs.getString('$_cachePrefix$key');
    if (jsonStr == null) return null;

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return CacheEntry.fromJson(
        json,
        (data) => fromJson(data as Map<String, dynamic>),
      );
    } catch (_) {
      return null;
    }
  }

  void _evictOldestMemoryCache() {
    if (_memoryCache.isEmpty) return;

    String? oldestKey;
    DateTime? oldestTime;

    for (final entry in _memoryCache.entries) {
      if (oldestTime == null || entry.value.timestamp.isBefore(oldestTime)) {
        oldestKey = entry.key;
        oldestTime = entry.value.timestamp;
      }
    }

    if (oldestKey != null) {
      _memoryCache.remove(oldestKey);
    }
  }

  /// Clear specific cache entry
  Future<void> remove(String key) async {
    _memoryCache.remove(key);
    await _prefs.remove('$_cachePrefix$key');
  }

  /// Clear all cache
  Future<void> clearAll() async {
    _memoryCache.clear();
    final keys = _prefs.getKeys().where((k) => k.startsWith(_cachePrefix));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  /// Clear expired cache entries
  Future<void> clearExpired() async {
    _memoryCache.removeWhere((_, entry) => entry.isExpired);

    final keys = _prefs.getKeys().where((k) => k.startsWith(_cachePrefix));
    for (final key in keys) {
      final jsonStr = _prefs.getString(key);
      if (jsonStr != null) {
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final timestamp =
              DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int);
          final ttl = Duration(milliseconds: json['ttl'] as int);
          if (DateTime.now().isAfter(timestamp.add(ttl))) {
            await _prefs.remove(key);
          }
        } catch (_) {
          await _prefs.remove(key);
        }
      }
    }
  }
}

/// Provider for CacheManager
@Riverpod(keepAlive: true)
Future<CacheManager> cacheManager(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  return CacheManager(prefs);
}
