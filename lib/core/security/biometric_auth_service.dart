import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Biometric Authentication Service
/// Supports Face ID, Touch ID, Fingerprint, and other biometric methods
class BiometricAuthService {
  static final BiometricAuthService _instance = BiometricAuthService._internal();
  factory BiometricAuthService() => _instance;
  BiometricAuthService._internal();

  final LocalAuthentication _auth = LocalAuthentication();
  bool _isInitialized = false;
  List<BiometricType> _availableBiometrics = [];

  /// Initialize the biometric service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _availableBiometrics = await getAvailableBiometrics();
      _isInitialized = true;
      debugPrint('✅ Biometric Auth initialized: $_availableBiometrics');
    } catch (e) {
      debugPrint('❌ Failed to initialize biometric auth: $e');
    }
  }

  /// Check if device supports biometric authentication
  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      debugPrint('❌ Error checking biometrics: ${e.message}');
      return false;
    }
  }

  /// Check if device is supported
  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      debugPrint('❌ Error checking device support: ${e.message}');
      return false;
    }
  }

  /// Get list of available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      debugPrint('❌ Error getting available biometrics: ${e.message}');
      return <BiometricType>[];
    }
  }

  /// Check if biometrics are available and enrolled
  Future<bool> isBiometricsAvailable() async {
    final canCheck = await canCheckBiometrics();
    final isSupported = await isDeviceSupported();
    final biometrics = await getAvailableBiometrics();

    return canCheck && isSupported && biometrics.isNotEmpty;
  }

  /// Authenticate with biometrics
  Future<BiometricAuthResult> authenticate({
    required String reason,
    bool useErrorDialogs = true,
    bool stickyAuth = true,
    bool biometricOnly = true,
  }) async {
    try {
      // Check if biometrics are available
      if (!await isBiometricsAvailable()) {
        return BiometricAuthResult(
          success: false,
          errorType: BiometricErrorType.notAvailable,
          errorMessage: 'Biometric authentication not available on this device',
        );
      }

      // Attempt authentication
      final authenticated = await _auth.authenticate(localizedReason: reason);

      if (authenticated) {
        debugPrint('✅ Biometric authentication successful');
        return BiometricAuthResult(success: true);
      } else {
        debugPrint('❌ Biometric authentication failed');
        return BiometricAuthResult(
          success: false,
          errorType: BiometricErrorType.authenticationFailed,
          errorMessage: 'Authentication failed',
        );
      }
    } on PlatformException catch (e) {
      debugPrint('❌ Biometric authentication error: ${e.code} - ${e.message}');

      final errorType = _mapPlatformException(e.code);
      return BiometricAuthResult(
        success: false,
        errorType: errorType,
        errorMessage: e.message ?? 'Authentication error',
      );
    }
  }

  /// Map platform exception code to error type
  BiometricErrorType _mapPlatformException(String code) {
    switch (code) {
      case 'NotAvailable':
      case 'NotEnrolled':
        return BiometricErrorType.notAvailable;
      case 'PasscodeNotSet':
        return BiometricErrorType.passcodeNotSet;
      case 'LockedOut':
      case 'PermanentlyLockedOut':
        return BiometricErrorType.lockedOut;
      default:
        return BiometricErrorType.unknown;
    }
  }

  /// Get human-readable biometric type name
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong Biometric';
      case BiometricType.weak:
        return 'Weak Biometric';
    }
  }

  /// Get friendly message for available biometrics
  String getAvailableBiometricsMessage() {
    if (_availableBiometrics.isEmpty) {
      return 'No biometric authentication available';
    }

    final names = _availableBiometrics.map((type) => getBiometricTypeName(type)).join(' or ');

    return 'Available: $names';
  }

  /// Quick check for Face ID availability (iOS)
  bool get hasFaceID => _availableBiometrics.contains(BiometricType.face);

  /// Quick check for Touch ID/Fingerprint availability
  bool get hasFingerprint => _availableBiometrics.contains(BiometricType.fingerprint);

  /// Stop authentication (cancel)
  Future<void> stopAuthentication() async {
    try {
      await _auth.stopAuthentication();
      debugPrint('🛑 Biometric authentication stopped');
    } catch (e) {
      debugPrint('❌ Error stopping authentication: $e');
    }
  }
}

/// Result of biometric authentication attempt
class BiometricAuthResult {
  final bool success;
  final BiometricErrorType? errorType;
  final String? errorMessage;

  BiometricAuthResult({required this.success, this.errorType, this.errorMessage});

  /// Get user-friendly error message
  String get userFriendlyMessage {
    if (success) return 'Authentication successful';

    switch (errorType) {
      case BiometricErrorType.notAvailable:
        return 'Biometric authentication is not available on this device';
      case BiometricErrorType.passcodeNotSet:
        return 'Please set up a passcode on your device first';
      case BiometricErrorType.lockedOut:
        return 'Too many failed attempts. Please try again later';
      case BiometricErrorType.authenticationFailed:
        return 'Authentication failed. Please try again';
      case BiometricErrorType.unknown:
      default:
        return errorMessage ?? 'An error occurred during authentication';
    }
  }
}

/// Types of biometric authentication errors
enum BiometricErrorType { notAvailable, passcodeNotSet, lockedOut, authenticationFailed, unknown }

/// Usage Examples:
/// 
/// ```dart
/// // Initialize
/// await BiometricAuthService().initialize();
/// 
/// // Check availability
/// if (await BiometricAuthService().isBiometricsAvailable()) {
///   // Show biometric login option
/// }
/// 
/// // Authenticate
/// final result = await BiometricAuthService().authenticate(
///   reason: 'Please authenticate to access your account',
/// );
/// 
/// if (result.success) {
///   // Proceed with login
/// } else {
///   // Show error
///   showError(result.userFriendlyMessage);
/// }
/// 
/// // Check specific biometric types
/// if (BiometricAuthService().hasFaceID) {
///   // Device has Face ID
/// }
/// 
/// if (BiometricAuthService().hasFingerprint) {
///   // Device has fingerprint
/// }
/// ```
