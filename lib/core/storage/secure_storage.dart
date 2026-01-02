import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage.g.dart';

/// Secure storage keys
abstract class SecureStorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String biometricEnabled = 'biometric_enabled';
  static const String encryptionKey = 'encryption_key';
  static const String deviceId = 'device_id';
}

/// Secure storage service for sensitive data (tokens, keys)
/// Uses iOS Keychain / Android Keystore
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(
            encryptedSharedPreferences: true,
          ),
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock_this_device,
          ),
        );

  /// Write a value securely
  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  /// Read a secure value
  Future<String?> read({required String key}) async {
    return await _storage.read(key: key);
  }

  /// Delete a secure value
  Future<void> delete({required String key}) async {
    await _storage.delete(key: key);
  }

  /// Check if a key exists
  Future<bool> containsKey({required String key}) async {
    return await _storage.containsKey(key: key);
  }

  /// Delete all secure storage
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  /// Read all values
  Future<Map<String, String>> readAll() async {
    return await _storage.readAll();
  }

  // Convenience methods for common operations

  /// Save access token
  Future<void> saveAccessToken(String token) async {
    await write(key: SecureStorageKeys.accessToken, value: token);
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await read(key: SecureStorageKeys.accessToken);
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String token) async {
    await write(key: SecureStorageKeys.refreshToken, value: token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await read(key: SecureStorageKeys.refreshToken);
  }

  /// Save user ID
  Future<void> saveUserId(String userId) async {
    await write(key: SecureStorageKeys.userId, value: userId);
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await read(key: SecureStorageKeys.userId);
  }

  /// Clear all auth data
  Future<void> clearAuthData() async {
    await delete(key: SecureStorageKeys.accessToken);
    await delete(key: SecureStorageKeys.refreshToken);
    await delete(key: SecureStorageKeys.userId);
  }

  /// Check if user has stored credentials
  Future<bool> hasStoredCredentials() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}

/// Provider for SecureStorageService
@riverpod
SecureStorageService secureStorage(Ref ref) {
  return SecureStorageService();
}
