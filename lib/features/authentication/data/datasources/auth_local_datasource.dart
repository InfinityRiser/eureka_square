import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user.dart';

/// Local data source interface for authentication
abstract class AuthLocalDataSource {
  /// Get cached user
  Future<User?> getCachedUser();

  /// Cache user
  Future<void> cacheUser(User user);

  /// Clear cached user
  Future<void> clearUser();
}

/// SharedPreferences implementation of local data source
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;

  static const String _cachedUserKey = 'CACHED_USER';

  AuthLocalDataSourceImpl({required SharedPreferences prefs}) : _prefs = prefs;

  @override
  Future<User?> getCachedUser() async {
    final jsonString = _prefs.getString(_cachedUserKey);
    if (jsonString == null) return null;

    try {
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return User.fromJson(jsonMap);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheUser(User user) async {
    final jsonString = json.encode(user.toJson());
    await _prefs.setString(_cachedUserKey, jsonString);
  }

  @override
  Future<void> clearUser() async {
    await _prefs.remove(_cachedUserKey);
  }
}
