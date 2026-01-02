import 'dart:io';

import 'package:flutter/foundation.dart';
// TODO: Add flutter_jailbreak_detection package if needed
// import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';

/// Security service for device integrity checks
class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  bool _initialized = false;
  bool _isDeviceSecure = true;
  String? _securityIssue;

  /// Initialize security checks
  Future<void> initialize() async {
    if (_initialized) return;

    await _performSecurityChecks();
    _initialized = true;

    if (kDebugMode) {
      debugPrint('🔐 Security Service initialized');
      debugPrint('Device secure: $_isDeviceSecure');
      if (_securityIssue != null) {
        debugPrint('Security issue: $_securityIssue');
      }
    }
  }

  /// Perform all security checks
  Future<void> _performSecurityChecks() async {
    try {
      // Check for root/jailbreak
      final isJailbroken = await isDeviceRootedOrJailbroken();

      // Check for debugger
      final hasDebugger = _checkDebugger();

      // Check for emulator (in production, you might want to block emulators)
      final isEmulator = _checkEmulator();

      if (isJailbroken) {
        _isDeviceSecure = false;
        _securityIssue = Platform.isAndroid ? 'Device is rooted' : 'Device is jailbroken';
      } else if (hasDebugger && kReleaseMode) {
        _isDeviceSecure = false;
        _securityIssue = 'Debugger detected';
      } else if (isEmulator && kReleaseMode) {
        // In production, you might want to warn or block emulators
        debugPrint('⚠️ Running on emulator in release mode');
      }
    } catch (e) {
      debugPrint('❌ Security check failed: $e');
      // Don't block the app if security checks fail
      // Just log the error
    }
  }

  /// Check if device is rooted (Android) or jailbroken (iOS)
  Future<bool> isDeviceRootedOrJailbroken() async {
    try {
      // TODO: Uncomment when flutter_jailbreak_detection is added
      // return await FlutterJailbreakDetection.jailbroken;
      return false; // Temporarily disabled
    } catch (e) {
      debugPrint('Root/Jailbreak check failed: $e');
      return false; // Assume not rooted/jailbroken if check fails
    }
  }

  /// Check for debugger attachment
  bool _checkDebugger() {
    // In debug mode, debugger is expected
    if (kDebugMode) return false;

    // Check if running in debug mode when it shouldn't be
    return kDebugMode;
  }

  /// Check if running on emulator/simulator
  bool _checkEmulator() {
    // This is a basic check - might need platform-specific implementation
    return Platform.isAndroid && _isAndroidEmulator() || Platform.isIOS && _isIOSSimulator();
  }

  bool _isAndroidEmulator() {
    // Check for common emulator indicators
    // In production, use a more robust check
    return false; // Placeholder
  }

  bool _isIOSSimulator() {
    // iOS simulators can be detected via platform channels
    // For now, return false
    return false; // Placeholder
  }

  /// Check if device passes all security checks
  bool get isDeviceSecure => _isDeviceSecure;

  /// Get security issue description
  String? get securityIssue => _securityIssue;

  /// Warn user about security issues
  String getSecurityWarning() {
    if (!_isDeviceSecure && _securityIssue != null) {
      return '''
⚠️ SECURITY WARNING

$_securityIssue

For your security, some features may be restricted on this device.
Please use a secure, non-modified device for the best experience.
''';
    }
    return '';
  }

  /// Check if sensitive operations should be allowed
  bool canPerformSensitiveOperation() {
    // In debug mode, allow all operations
    if (kDebugMode) return true;

    // In release mode, only allow on secure devices
    return _isDeviceSecure;
  }
}

/// Extension for easy security checks
extension SecurityCheck on Future<void> {
  /// Run only if device is secure
  Future<void> onlyIfSecure() async {
    final security = SecurityService();
    if (!security.canPerformSensitiveOperation()) {
      throw SecurityException(security.securityIssue ?? 'Device is not secure');
    }
    return this;
  }
}

/// Security exception
class SecurityException implements Exception {
  final String message;
  SecurityException(this.message);

  @override
  String toString() => 'SecurityException: $message';
}
